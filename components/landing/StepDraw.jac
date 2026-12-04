glob STEPS: list[list[str]] = [
         ["To do", "start", "sky"],
         ["Doing", "active", "indigo"],
         ["Review", "handoff", "rose"],
         ["Done", "done", "emerald"],
     ],
     CHIP: str = "inline-flex min-h-[26px] items-center rounded-md border px-2 py-0.5 text-[12.5px]";

def:pub StepDraw -> JsxElement;
