-- pub-by-year.lua
-- Builds the Publications page from references.bib:
--   * splits entries into International Journals / Domestic Journals /
--     Book Chapters
--   * sorts each group newest year first, with a heading per year
--
-- Citation styles sort by author by default, so the order of entries in
-- references.bib has no effect on the page. This filter decides the order.
--
-- An entry is "domestic" when it has  keywords = {domestic}  in the bib file.
-- Within a year, entries keep the citation style's author order.

local SECTIONS = {
  { key = "international", title = "International Journals" },
  { key = "domestic",      title = "Domestic Journals (국내 학술지)" },
  { key = "chapter",       title = "Book Chapters" },
}

local function year_of(ref)
  local issued = ref.issued
  if issued == nil then return nil end
  local s = type(issued) == "string" and issued or pandoc.utils.stringify(issued)
  return tonumber(s:match("(%d%d%d%d)"))
end

local function group_of(ref)
  local kw = ref.keyword and pandoc.utils.stringify(ref.keyword):lower() or ""
  if kw:match("domestic") then return "domestic" end
  if ref.type == "chapter" then return "chapter" end
  return "international"
end

-- Co-first authors:  keywords = {cofirst=2}  in references.bib puts a
-- superscript dagger after the first 2 author names. (citeproc strips any
-- formatting written inside the author field, so it has to happen here.)
--
-- Works on the rendered author list, which in this style reads
--   "Family, Given, Given Family, ..., and Given Family. YEAR."
-- The first author's name ends at the 2nd comma, every later name at the
-- next comma, and the last name at the token just before the year.
function mark_cofirst(blk, n)
  return blk:walk({
    Para = function(p)
      local ends = {}   -- indices of Str tokens that end a comma group
      local year_at = nil
      for i, el in ipairs(p.content) do
        if el.t == "Str" then
          if el.text:match("^%d%d%d%d[a-z]?%.$") then year_at = i; break end
          if el.text:match(",$") then table.insert(ends, i) end
        end
      end
      if not year_at then return nil end
      -- last author ends at the Str just before the year
      for j = year_at - 1, 1, -1 do
        if p.content[j].t == "Str" then table.insert(ends, j); break end
      end
      for k = 1, n do
        local idx = ends[k + 1]
        if idx then
          local s = p.content[idx]
          local word, punct = s.text:match("^(.-)([,%.]?)$")
          p.content[idx] = pandoc.Span({ pandoc.Str(word),
            pandoc.Superscript({ pandoc.Str("†") }), pandoc.Str(punct) })
        end
      end
      return p
    end
  })
end

function Pandoc(doc)
  local info = {}
  for _, ref in ipairs(pandoc.utils.references(doc)) do
    local status = (ref.status and pandoc.utils.stringify(ref.status) or "")
      .. " " .. (ref.note and pandoc.utils.stringify(ref.note) or "")
    local kw = ref.keyword and pandoc.utils.stringify(ref.keyword) or ""
    info[ref.id] = {
      year = year_of(ref) or 0,
      group = group_of(ref),
      cofirst = tonumber(kw:match("cofirst%s*=%s*(%d+)")),
      inpress = status:lower():gsub("%s", ""):match("inpress") ~= nil,
    }
  end

  -- Quarto runs citeproc after Lua filters, so the #refs div is still empty
  -- here. Run citeproc ourselves, then drop the bibliography metadata so it
  -- does not run a second time.
  doc = pandoc.utils.citeproc(doc)
  doc.meta.bibliography = nil
  doc.meta.references = nil
  doc.meta.nocite = nil

  doc.blocks = doc.blocks:walk({
    Div = function(div)
      if div.identifier ~= "refs" then return nil end

      local groups = {}
      for _, s in ipairs(SECTIONS) do groups[s.key] = {} end

      for i, blk in ipairs(div.content) do
        if blk.t == "Div" and blk.identifier:match("^ref%-") then
          local key = blk.identifier:gsub("^ref%-", "")
          local meta = info[key] or { year = 0, group = "international" }
          if meta.cofirst then blk = mark_cofirst(blk, meta.cofirst) end
          -- The citation style ignores pubstate/note, so mark in-press
          -- papers here:  pubstate = {inpress}  in references.bib
          if meta.inpress then
            blk = blk:walk({
              Para = function(p)
                p.content:extend({ pandoc.Space(),
                  pandoc.Emph({ pandoc.Str("In"), pandoc.Space(),
                                pandoc.Str("press.") }) })
                return p
              end
            })
          end
          table.insert(groups[meta.group],
            { year = meta.year, pos = i, block = blk })
        end
      end

      local out = pandoc.List()
      for _, s in ipairs(SECTIONS) do
        local entries = groups[s.key]
        if #entries > 0 then
          table.sort(entries, function(a, b)
            if a.year ~= b.year then return a.year > b.year end
            return a.pos < b.pos
          end)
          out:insert(pandoc.Header(2, s.title,
            pandoc.Attr("pub-" .. s.key, { "pub-section" })))
          local current = nil
          for _, e in ipairs(entries) do
            if e.year ~= current then
              current = e.year
              local label = current > 0 and tostring(current) or "In press"
              out:insert(pandoc.Header(3, label,
                pandoc.Attr("", { "pub-year" })))
            end
            out:insert(e.block)
          end
        end
      end
      div.content = out
      return div
    end
  })
  return doc
end
