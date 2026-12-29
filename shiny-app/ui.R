library(shiny)

shinyUI(fluidPage(
  tags$head(tags$style(HTML("
    .answer { font-size: 46px; font-weight: 700; color: #1c7ed6; line-height: 1.1; }
    .advice { font-size: 17px; margin: 6px 0 18px; }
    .howto  { background: #f1f3f5; border-radius: 6px; padding: 12px 16px; margin-bottom: 18px; }
  "))),
  titlePanel("Will I See Old Faithful Erupt?"),
  div(class = "howto",
      strong("How to use this app: "),
      "you are standing at the Old Faithful geyser in Yellowstone. Set the three sliders on the left. ",
      "The app works out your chance of seeing the next eruption before you have to leave. ",
      "Open the Help tab for more detail."),
  sidebarLayout(
    sidebarPanel(
      sliderInput("last", "1. How long did the last eruption last? (minutes)",
                  min = 1.5, max = 5, value = 4, step = 0.1),
      sliderInput("since", "2. How long ago did it start? (minutes)",
                  min = 0, max = 90, value = 30, step = 1),
      sliderInput("stay", "3. How much longer can you stay? (minutes)",
                  min = 5, max = 120, value = 45, step = 5),
      checkboxInput("showline", "Show the prediction line on the chart", TRUE)
    ),
    mainPanel(
      tabsetPanel(
        tabPanel("Your chance", br(),
                 div(class = "answer", textOutput("chance")),
                 div(class = "advice", textOutput("advice")),
                 plotOutput("waitplot", height = "300px"),
                 tableOutput("details")),
        tabPanel("The data", br(),
                 p("Each dot is one eruption. Longer eruptions are followed by longer waits. ",
                   "The orange lines mark the eruption length you entered and its predicted wait."),
                 plotOutput("scatter", height = "400px")),
        tabPanel("Help", br(),
                 h4("What the sliders mean"),
                 tags$ul(
                   tags$li(strong("Last eruption: "), "how long the water kept shooting up last time."),
                   tags$li(strong("How long ago: "), "minutes since that eruption started."),
                   tags$li(strong("Can stay: "), "minutes you can still wait from now.")),
                 h4("What you get"),
                 tags$ul(
                   tags$li("The big number is your chance of seeing an eruption before you leave."),
                   tags$li("The chart shows when the next eruption is likely. The blue area is the time you are there."),
                   tags$li("The table gives the predicted wait and a range that covers 90% of cases.")),
                 h4("Try this"),
                 p("Set the last eruption to 2 minutes, then to 4.5 minutes, and leave the other sliders alone. ",
                   "Your chance drops, because a long eruption is followed by a longer wait."),
                 h4("How it works"),
                 p("A straight-line model (linear regression) is fitted to 272 eruptions in R's built-in ",
                   code("faithful"), " data set. It predicts the wait from the length of the last eruption. ",
                   "The app then takes into account the time that has already passed without an eruption."),
                 h4("Please note"),
                 p("The data was collected in the 1980s and the geyser has slowed down since, so this is a ",
                   "demonstration. For a real visit, check the National Park Service prediction."))
      )
    )
  )
))
