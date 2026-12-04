glob FILTER_SET_MAX: int = 50,
     FILTER_NAME_MAX: int = 60,
     FILTER_VALUE_MAX: int = 200,
     FILTER_CHOICES: dict[str, list[str]] = {
         "priority": PRIORITIES,
         "estimate": ["yes", "no"],
         "done": ["hide"],
     };
def clean_filters(page: str, raw: dict[str, str]) -> dict[str, str];

def refusal(error: str, message: str) -> dict[str, any];
def name_taken(sets: list[FilterSet], name: str, except_id: str) -> bool;

walker:prot SetBoardFilters {
    has filters: dict[str, str] = {},
        set_id: str = "",
        reports: list[dict[str, any]] = [];

    can start with Root entry;

    can keep with FilterSets entry;
}

walker:prot SaveFilterSet {
    has set_id: str = "",
        name: str = "",
        page: str = "board",
        filters: dict[str, str] = {},
        reports: list[dict[str, any]] = [];

    can start with Root entry;

    can create with FilterSets entry;

    can update with FilterSet entry;
}

walker:prot DeleteFilterSet {
    has set_id: str = "",
        reports: list[dict[str, any]] = [];

    can start with Root entry;

    can remove with FilterSet entry;
}
