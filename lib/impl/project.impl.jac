impl currentProject -> str {
    try {
        return localStorage.getItem(PROJECT_KEY) or "";
    } except Exception as e {
        return "";
    }
}

impl pickProject(projectId: str) {
    w: any = window;
    try {
        localStorage.setItem(PROJECT_KEY, projectId);
    } except Exception as e {
        w.console.warn("The project pick is not kept in this browser", e);
    }
    w.dispatchEvent(new(w.CustomEvent, "flowline:project", {"detail": projectId}));
}
