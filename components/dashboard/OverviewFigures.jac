glob FIGURE_LABELS: list[str] = ["Done this week", "Added this week", "Open", "Overdue"],
     RULES: list[str] = [
         "border-r border-b @min-[36rem]:border-b-0",
         "border-b @min-[36rem]:border-r @min-[36rem]:border-b-0",
         "border-r",
         "",
     ];

def:pub OverviewFigures(figures: list[dict[str, any]], placeholder: bool = False) -> JsxElement;
