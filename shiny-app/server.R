library(shiny)

fit <- lm(waiting ~ eruptions, data = faithful)

# Chance that the next eruption starts within `stay` minutes from now, given
# that none has started in the `since` minutes since the last one.
eruption_chance <- function(last, since, stay) {
  p  <- predict(fit, data.frame(eruptions = last), se.fit = TRUE)
  sd <- sqrt(p$se.fit^2 + p$residual.scale^2)
  still_waiting <- pt((since - p$fit) / sd, p$df, lower.tail = FALSE)
  after_leaving <- pt((since + stay - p$fit) / sd, p$df, lower.tail = FALSE)
  list(chance = unname(1 - after_leaving / still_waiting),
       wait = unname(p$fit), sd = unname(sd), df = p$df)
}

shinyServer(function(input, output) {

  result <- reactive(eruption_chance(input$last, input$since, input$stay))

  output$chance <- renderText({
    pct <- 100 * result()$chance
    if (pct > 99) "More than 99%" else if (pct < 1) "Less than 1%" else sprintf("%.0f%%", pct)
  })

  output$advice <- renderText({
    ch <- result()$chance
    if (ch >= 0.9) "You will almost certainly see it. Stay where you are."
    else if (ch >= 0.5) "More likely than not. It is worth waiting."
    else if (ch >= 0.1) "Possible, but don't count on it. Stay longer if you can."
    else "Very unlikely in that time. Come back later."
  })

  output$waitplot <- renderPlot({
    r <- result()
    x <- seq(20, 130, length.out = 600)
    y <- dt((x - r$wait) / r$sd, r$df) / r$sd
    from <- input$since; to <- input$since + input$stay
    par(mar = c(4.5, 1, 2.5, 1), cex = 1.1)
    plot(x, y, type = "n", yaxt = "n", ylab = "", bty = "n", xlim = c(0, 130),
         xlab = "Minutes since the last eruption started",
         ylim = c(0, 1.15 * max(y)), main = "When is the next eruption likely?")
    inside <- x >= from & x <= to
    if (any(inside))
      polygon(c(min(x[inside]), x[inside], max(x[inside])), c(0, y[inside], 0),
              col = "#a5d8ff", border = NA)
    lines(x, y, lwd = 3, col = "#1c7ed6")
    abline(v = c(from, to), lty = 2, col = "grey40")
    top <- 1.12 * max(y)
    text(from, top, "now", pos = 2, col = "grey30")
    if (to < 126) text(to, top, "you leave", pos = 4, col = "grey30")
  })

  output$details <- renderTable({
    r <- result()
    half <- qt(0.95, r$df) * r$sd
    data.frame(
      "Predicted wait after the last eruption" = sprintf("%.0f minutes", r$wait),
      "90% range" = sprintf("%.0f to %.0f minutes", r$wait - half, r$wait + half),
      "Predicted time from now" =
        if (r$wait > input$since) sprintf("about %.0f minutes", r$wait - input$since)
        else "due any moment",
      check.names = FALSE)
  })

  output$scatter <- renderPlot({
    r <- result()
    par(mar = c(4.5, 4.5, 1, 1), cex = 1.1)
    plot(waiting ~ eruptions, faithful, pch = 19, col = "#1c7ed680", bty = "n",
         xlab = "Length of eruption (minutes)", ylab = "Wait until the next one (minutes)")
    if (input$showline) abline(fit, lwd = 3, col = "#1c7ed6")
    segments(input$last, 0, input$last, r$wait, lty = 2, lwd = 2, col = "#e8590c")
    segments(0, r$wait, input$last, r$wait, lty = 2, lwd = 2, col = "#e8590c")
    points(input$last, r$wait, pch = 19, cex = 2, col = "#e8590c")
  })
})
