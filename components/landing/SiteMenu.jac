glob:pub DOCS_URL: str = "https://kashmithnisakya.github.io/flowline/",
         REPO_URL: str = "https://github.com/kashmithnisakya/flowline",
         SECTIONS: list[list[str]] = [
             ["Flow line", "#draw"],
             ["AI", "#ai"],
             ["GitHub", "#github"],
             ["FAQ", "#faq"],
         ];

glob MENU_LINK: str = "flex min-h-11 items-center rounded-md px-3 text-sm font-medium "
    "text-text-secondary hover:bg-accent hover:text-foreground";

def:pub SiteMenu(loggedIn: bool, onClose: Callable[[], any]) -> JsxElement;
