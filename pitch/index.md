---
title       : Will I See Old Faithful Erupt?
subtitle    : A small Shiny app that tells visitors if it is worth waiting
author      : Xuan Khoi Nguyen
job         : December 29, 2026
framework   : io2012
highlighter : highlight.js
hitheme     : tomorrow
widgets     : []
mode        : selfcontained
knit        : slidify::knit2slides
---

## The problem

<style>
slide h2, slide hgroup h2, .title-slide hgroup h1, .title-slide hgroup h2 { font-family: 'Open Sans', Arial, sans-serif !important; letter-spacing: -0.5px; }
slide:not(.title-slide) h2 { color: #1864ab !important; }
slide b, slide strong { font-weight: 700; }
slide p, slide li { text-align: left; }
.title-slide { background: #1864ab !important; }
.title-slide hgroup h1, .title-slide hgroup h2, .title-slide p { color: #fff !important; }
slides > slide:not(.nobackground):after { display: none !important; }
img.chart { display: block; margin: 0 auto; max-width: 780px; }
</style>

You reach the geyser. It erupted a while ago, and your bus leaves soon.

**Should you wait, or go and see something else?**

- An average wait doesn't help much. Across 272 recorded eruptions, waits ran from 43 to 96 minutes.
- But there is a clue: the length of the **last** eruption tells you a lot about the next wait.

The app turns that clue into one number: **your chance of seeing it before you leave.**

---

## The clue: long eruption, long wait


```r
fit <- lm(waiting ~ eruptions, data = faithful)
```

<img class="chart" src="assets/fig/clue-1.png" alt="Longer eruptions are followed by longer waits">

Each extra minute of eruption adds about **10.7 minutes** of waiting. This explains **81%** of the variation.

---

## The calculation, run live in this slide

The last eruption lasted 4 minutes and started 30 minutes ago. You can stay 45 more.


```r
p  <- predict(fit, data.frame(eruptions = 4), se.fit = TRUE)
sd <- sqrt(p$se.fit^2 + p$residual.scale^2)
not_yet <- function(t) pt((t - p$fit) / sd, p$df, lower.tail = FALSE)
chance  <- 1 - not_yet(30 + 45) / not_yet(30)
round(100 * unname(chance))
```

```
## [1] 41
```

So you have about a **41% chance**. The app does this again every time you move a slider.

---

## Try it

- **Three sliders:** last eruption, time since then, and time you can stay
- **One clear answer,** with advice in plain words and a chart
- **Built-in help,** so no statistics needed

**App:** [Open the app on Posit Connect Cloud](https://01a2c53e-9d2d-d548-bbb3-a9d0c7bf661e.share.connect.posit.cloud/)

**Code:** [github.com/khoinguyenvn48/developing-data-products](https://github.com/khoinguyenvn48/developing-data-products)

<small>The data is R's built-in `faithful` set from the 1980s. The geyser has slowed down since, so treat the app as a demonstration.</small>
