glob HUES: list[str] = [
         "bg-avatar-1 text-white",
         "bg-avatar-2 text-white",
         "bg-avatar-3 text-white",
         "bg-avatar-4 text-white",
         "bg-avatar-5 text-white",
         "bg-avatar-6 text-white",
         "bg-avatar-7 text-white",
         "bg-avatar-8 text-white",
     ],
     KEY_HUE: dict[str, str] = {
         "sky": "bg-avatar-1 text-white",
         "indigo": "bg-avatar-2 text-white",
         "amber": "bg-avatar-3 text-white",
         "rose": "bg-avatar-4 text-white",
         "emerald": "bg-avatar-5 text-white",
         "slate": "bg-avatar-6 text-white",
     },
     DOTS: list[str] = ["bg-chart-1", "bg-chart-2", "bg-chart-3", "bg-chart-4", "bg-chart-5"],
     SIZES: dict[str, str] = {
         "xs": "h-6 w-6 text-xs",
         "sm": "h-6 w-6 text-xs",
         "md": "h-8 w-8 text-xs",
     };

def hashOf(name: str, buckets: int) -> int;
def:pub hueFor(name: str, color: str = "") -> str;
def:pub dotFor(name: str) -> str;
def:pub initials(name: str) -> str;

def:pub Avatar(name: str, size: str = "sm", className: str = "", color: str = "") -> JsxElement;
def:pub AvatarStack(names: list[str], max: int = 3, size: str = "xs") -> JsxElement;
