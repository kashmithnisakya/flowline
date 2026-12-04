import from stdjac { RemoteError, encode }
import time;
import logging;

glob MODEL_NAME_MAX: int = 100,
     ATTENTION_DAYS: int = 14,
     RUNS_PAGE: int = 30,
     RUNS_PAGE_MAX: int = 300,
     log: logging.Logger = logging.getLogger("flowline.agents");

def refusal(error: str, message: str) -> dict[str, any];

def catalogue_entry(key: str) -> dict[str, any];
def settings_problem(key: str, mode: str, instructions: str, model: str) -> dict[str, any];
def kept_steps(holder: Root, ids: list[str]) -> list[str];

def read_ai(holder: Root) -> AiSettings;

walker:prot ListResponsibilities {
    has reports: list[AiSettings] = [];

    can start with Root entry;
}

walker:prot SetAiEnabled {
    has enabled: bool = False;

    can start with Root entry;

    can turn with AgentRuns entry;
}

walker:prot SaveResponsibility {
    has responsibility_id: str = "",
        role_id: str = "",
        key: str = "code_review",
        enabled: bool = True,
        on_steps: list[str] = [],
        instructions: str = "",
        mode: str = "comment",
        model: str = "";

    can start with Root entry;

    can create with Role entry;

    can update with Responsibility entry;

    def apply(holder: Root, r: Responsibility);
}

walker:prot DeleteResponsibility {
    has responsibility_id: str = "";

    can start with Root entry;

    can remove with Responsibility entry;
}

walker:prot ListRuns {
    has task_id: str = "",
        reports: list[list[AgentRunView]] = [];

    can start with Root entry;

    can gather with AgentRuns entry;
}

def attention_runs(box: AgentRuns) -> list[AgentRun];

walker:prot ListAgentRuns {
    has attention: bool = False,
        page: int = 1,
        page_size: int = RUNS_PAGE,
        reports: list[AgentRunPage] = [];

    can start with Root entry;

    can gather with AgentRuns entry;
}

walker find_run {
    has run_id: str = "";

    can locate with Root entry;
}

def settle_run_task(holder: Root, run: AgentRun, stamp: str);

walker:prot RetryRun(find_run) {
    can retry with AgentRun entry;
}

walker:prot CancelRun(find_run) {
    can cancel with AgentRun entry;
}

walker:prot CheckReviewService {
    can check with Root entry;
}
