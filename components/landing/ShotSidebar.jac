glob NAV: str = "flex h-[30px] items-center gap-2 rounded-md px-2 text-text-secondary",
     PROJECTS: list[list[str]] = [
         ["Checkout rewrite", "bg-project-1", "10"],
         ["Mobile app", "bg-project-2", "6"],
         ["Docs site", "bg-project-3", "2"],
     ];

def Glyph(d: str) -> JsxElement;

def:pub ShotSidebar -> JsxElement;
