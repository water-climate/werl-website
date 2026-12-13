# CWER Lab 연구실 홈페이지

Climate–Water–Energy Resilience Lab (CWER Lab) · 경기대학교

Quarto로 만들어졌고 GitHub Pages로 배포됩니다.

---

## 1. 처음 한 번만 하는 설정

이 폴더를 RStudio에서 프로젝트로 열고, 콘솔에서 순서대로 실행하세요.

```r
# Git 저장소 초기화
usethis::use_git()

# GitHub에 저장소를 만들고 연결 (public으로)
usethis::use_github(private = FALSE)
```

`use_github()`이 브라우저를 열어 새 저장소를 보여주면 성공입니다.

---

## 2. 로컬에서 미리보기

RStudio Terminal에서:

```
quarto preview
```

브라우저가 열리고, 파일을 저장할 때마다 자동으로 새로고침됩니다. 글을 쓰는
동안 이 창을 켜두세요. 끝낼 때는 터미널에서 Ctrl+C.

---

## 3. 배포

```
quarto publish gh-pages
```

첫 실행 때 `gh-pages` 브랜치를 만들지 묻습니다. Y를 누르세요. 1~2분 뒤
아래 주소에서 사이트가 열립니다.

```
https://water-climate.github.io/werl-website
```

바로 안 보이면 GitHub 저장소의 Settings → Pages에서 Source가
`Deploy from a branch` / `gh-pages` / `/ (root)`로 되어 있는지 확인하세요.

---

## 4. 파일 구조

| 파일 | 역할 |
|------|------|
| `_quarto.yml` | 사이트 제목, 상단 메뉴, 테마. 메뉴를 바꾸려면 여기 |
| `theme.scss` | 색과 글꼴. 손댈 일은 거의 없습니다 |
| `index.qmd` | 첫 화면 (영문) |
| `index-ko.qmd` | 첫 화면 (국문) |
| `research.qmd` | 연구 분야 4개 축 |
| `people.qmd` | 구성원 |
| `publications.qmd` | 논문 목록 (자동 생성) |
| `references.bib` | **논문을 추가하는 곳** |
| `teaching.qmd` | 강의 |
| `contact.qmd` | 연락처 및 모집 안내 |
| `images/` | 사진, 로고, favicon |

---

## 5. 자주 하는 작업

**논문 추가** — `references.bib` 맨 위에 BibTeX 항목을 붙여넣고 저장.
Publications 페이지는 알아서 갱신됩니다.

**학생 추가** — `people.qmd`의 주석 처리된 블록을 복사해서 쓰세요. 사진은
`images/` 폴더에 넣고 세로 3:4 비율로 잘라두면 깔끔합니다.

**메뉴 추가** — `_quarto.yml`의 `navbar` 아래에 `href`와 `text` 한 쌍을
추가하고, 같은 이름의 `.qmd` 파일을 만드세요.

**변경사항 반영** — 편집 → 저장 → `quarto publish gh-pages`. 그게 전부입니다.

---

## 6. 아직 채워야 하는 것

- [ ] `images/logo.png`, `images/favicon.png` 넣기 (없으면 `_quarto.yml`에서 두 줄 삭제)
- [ ] `images/kyungmin-sung.jpg` 프로필 사진
- [ ] `index.qmd`의 첫 문단을 본인 문장으로 다시 쓰기
- [ ] `references.bib`의 예시 항목 2개를 실제 논문으로 교체
- [ ] `contact.qmd`의 건물·호실 확인
- [ ] `teaching.qmd`의 Digital Water Environment Design 설명
