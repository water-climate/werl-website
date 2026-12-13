# research_cover.R
# Draws the Research page banner (images/research_cover.jpg), 3840 x 720 px.
#
#   Rscript images/research_cover.R        (run from the project root)
#
# The banner is shown 300 px tall with background-size: cover, so wide screens
# crop the top and bottom and narrow screens crop the sides. Everything that
# matters (labels, record, tree-ring core) sits inside the middle ~60% of the
# height, and the right edge has padding so PROJECTED survives side crops.
#
# R port of research_cover.py (no Python on this machine). Changes from the
# Python version: wider canvas, content pulled into a safe band, and the
# tree-ring core drawn with one ring per 4 years so the rings read as rings.

INK    <- "#10202b"
WET    <- "#4f9bb8"
DRY    <- "#d9873a"
LATE   <- "#3e2a17"

set.seed(1947)

# ---- synthetic hydroclimate index, 1400-2100 -------------------------------
yrs <- 1400:2100
n <- length(yrs)
x <- numeric(n)
for (i in 2:n) x[i] <- 0.55 * x[i - 1] + rnorm(1)
lf <- 0.6 * sin(2 * pi * (yrs - 1400) / 67) +
      0.4 * sin(2 * pi * (yrs - 1400) / 23 + 1.1)
bumps <- list(c(1580, 18, -1.6), c(1640, 12, -1.3), c(1790, 10, 1.2),
              c(1877, 6, -1.8), c(1940, 8, 1.0), c(2015, 6, -1.4))
for (b in bumps) lf <- lf + b[3] * exp(-0.5 * ((yrs - b[1]) / b[2])^2)
x <- 0.75 * x + lf
past <- yrs < 2025
x <- (x - mean(x[past])) / sd(x[past])

fut <- yrs > 2025
t <- ifelse(fut, (yrs - 2025) / 75, 0)
x <- x * (1 + 0.6 * t) - 0.5 * t

unc <- ifelse(yrs < 1950, 0.55 + 0.35 * (1950 - yrs) / 550, 0)

smooth_edge <- function(a, k) {
  pad <- c(rep(a[1], k %/% 2), a, rep(a[length(a)], k %/% 2))
  as.numeric(stats::filter(pad, rep(1 / k, k), sides = 2))[(k %/% 2 + 1):(k %/% 2 + length(a))]
}
nf <- sum(fut)
tt <- t[fut]
ens <- t(sapply(1:14, function(k) {
  e <- numeric(nf)
  for (i in 2:nf) e[i] <- 0.55 * e[i - 1] + rnorm(1)
  e <- smooth_edge(x[fut][1] + 0.9 * e * (1 + 0.7 * tt) - 0.55 * tt, 9)
  e - e[1] + x[fut][1]
}))

# ---- canvas ----------------------------------------------------------------
W <- 3840; H <- 720
XL <- c(1400, 2150)            # right padding beyond 2100 for side crops
out <- if (file.exists("images")) "images/research_cover.jpg" else "research_cover.jpg"
jpeg(out, width = W, height = H, quality = 92, type = "cairo", bg = INK)
par(mar = c(0, 0, 0, 0), oma = c(0, 0, 0, 0), bg = INK)

panel <- function(y0, y1, ylim) {
  par(fig = c(0, 1, y0, y1), new = TRUE, mar = c(0, 0, 0, 0))
  plot.new()
  plot.window(xlim = XL, ylim = ylim, xaxs = "i", yaxs = "i")
}
plot.new()

# fade-in from the left so the page title has calm space
alpha_at <- function(y) pmin(pmax(0.25 + 0.75 * (y - 1400) / 260, 0.25), 1)
col_a <- function(col, a) mapply(function(c, aa) adjustcolor(c, alpha.f = aa), col, a)

# ---- main record: fig y 0.43 - 0.71 ----------------------------------------
panel(0.43, 0.71, c(-3.4, 3.4))
yp <- yrs[!fut]; xp <- x[!fut]
a <- ifelse(yp >= 1950, 0.95, 0.5) * alpha_at(yp)
rect(yp - 0.42, 0, yp + 0.42, xp, col = col_a(ifelse(xp >= 0, WET, DRY), a),
     border = NA)

m <- yrs < 1950
polygon(c(yrs[m], rev(yrs[m])), c(x[m] - unc[m], rev(x[m] + unc[m])),
        col = adjustcolor("white", 0.05), border = NA)

k <- 31
sm <- as.numeric(stats::filter(xp, rep(1 / k, k), sides = 2))
lines(yp, sm * 1.6, col = adjustcolor("white", 0.75), lwd = 3.2)

yf <- yrs[fut]
for (i in 1:9) lines(yf, ens[i, ], col = adjustcolor("white", 0.22), lwd = 1.3)
q <- apply(ens, 2, quantile, c(0.1, 0.5, 0.9))
polygon(c(yf, rev(yf)), c(q[1, ], rev(q[3, ])), col = adjustcolor(DRY, 0.16),
        border = NA)
lines(yf, q[2, ], col = adjustcolor(DRY, 0.95), lwd = 3.6)

abline(h = 0, col = adjustcolor("white", 0.25), lwd = 1.3)
abline(v = c(1950, 2025), col = adjustcolor("white", 0.30), lwd = 1.3, lty = "22")

# ---- tree-ring core: fig y 0.28 - 0.38 -------------------------------------
# One ring per 4 years, width ~ wetness, so ~155 rings across the core and
# each ring is wide enough on screen to read as earlywood + latewood.
panel(0.28, 0.38, c(0, 1))
core_end <- 2025
step <- 4
grp <- (yrs[past] - 1400) %/% step
wet <- tapply(x[past], grp, mean)
rw <- pmin(pmax(1 + 0.55 * wet, 0.3), 2.2)
rw <- rw / sum(rw) * (core_end - 1400)          # fill the core exactly
edges <- 1400 + c(0, cumsum(rw))
nr <- length(rw)
lwf <- ifelse(rw / mean(rw) > 0.9, 0.20, 0.38)   # narrow rings: more latewood
split <- edges[-1] - rw * lwf
mid <- (edges[-1] + edges[-(nr + 1)]) / 2
aa <- alpha_at(mid)
ew <- sapply(1:nr, function(i) {
  v <- pmin(pmax(c(0.84, 0.70, 0.50) + rnorm(1, 0, 0.03), 0), 1)
  rgb(v[1], v[2], v[3])
})
rect(edges[-(nr + 1)], 0.06, split, 0.94, col = col_a(ew, 0.95 * aa), border = NA)
rect(split, 0.06, edges[-1], 0.94, col = col_a(rep(LATE, nr), 0.95 * aa), border = NA)
# a crisp ring boundary line at the end of each latewood band
segments(edges[-1], 0.06, edges[-1], 0.94,
         col = col_a(rep("#24170b", nr), aa), lwd = 1.6)

# cylindrical shading + highlight on the core
g <- seq(-1, 1, length.out = 80)
yb <- seq(0.06, 0.94, length.out = 81)
rect(1400, yb[-81], core_end, yb[-1],
     col = sapply(0.5 * g^2, function(al) adjustcolor("black", al)),
     border = NA)
rect(1400, yb[-81], core_end, yb[-1],
     col = sapply(0.12 * exp(-((g - 0.35) / 0.2)^2), function(al) adjustcolor("white", al)),
     border = NA)
rect(1400, 0.06, core_end, 0.94, border = adjustcolor("black", 0.35), lwd = 1.2)

# ---- labels ----------------------------------------------------------------
par(fig = c(0, 1, 0, 1), new = TRUE, mar = c(0, 0, 0, 0))
plot.new()
plot.window(xlim = XL, ylim = c(0, 1), xaxs = "i", yaxs = "i")
lab_col <- adjustcolor("white", 0.6)
cx <- 2.1
text(1950 - 4, 0.74, "TREE-RING RECONSTRUCTION", adj = c(1, 0.5),
     col = lab_col, family = "mono", cex = cx)
text((1950 + 2025) / 2, 0.74, "OBSERVED", adj = c(0.5, 0.5),
     col = lab_col, family = "mono", cex = cx)
text(2025 + 4, 0.74, "PROJECTED", adj = c(0, 0.5),
     col = lab_col, family = "mono", cex = cx)
for (yv in seq(1500, 2000, 100)) {
  text(yv, 0.245, yv, col = adjustcolor("white", 0.45 * alpha_at(yv)),
       family = "mono", cex = 1.9)
}

invisible(dev.off())
cat("wrote", out, "\n")
