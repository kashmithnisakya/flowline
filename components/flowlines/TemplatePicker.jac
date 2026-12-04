glob PLAIN: dict[str, str] = {
         "simple": "Four steps most teams already use. Work goes from To do to Doing to Review, "
             "and Review can send it back.",
         "jaseci": "Seven steps across four roles for a team shipping from GitHub. Issues are "
             "validated and picked, labels and merges move the work, and oversight decides when it "
             "is done.",
     },
     RECOMMENDED: str = "simple";
def templateRows -> list[dict[str, any]];

def:pub TemplatePicker(
    applying: str = "", onPick: Callable[[str], any] = None, onScratch: Callable[[], any] = None
) -> JsxElement;
