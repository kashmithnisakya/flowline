obj QA {
    has q: str,
        a: str;
}

glob FAQS: list[QA] = [
    QA(
        q="What does the AI see?",
        a="A responsibility, only while AI is on and only for a task it runs on, sees the changed "
            "files of its linked pull request, the task's title and first note line, and your "
            "team's instructions. Ask, when you use it, sees a summary of the workspace: counts, "
            "blocked, overdue, aging and in-review tasks, people, projects and recent log lines. "
            "Both go to the model provider your server is set up with.",
    ),
    QA(
        q="Where does my data live?",
        a="Flowline is open source under the MIT license. Each workspace is its own isolated "
            "graph, and you can run your own server.",
    ),
    QA(
        q="Do my teammates need their own accounts?",
        a="No. One account runs the workspace. Teammates are people you add and assign tasks to.",
    ),
    QA(
        q="Can two people manage the same workspace?",
        a="Not yet. Today one account is one workspace.",
    ),
    QA(
        q="Can we import from another tool?",
        a="Only from GitHub: issues from the repositories you connect become tasks. Everything "
            "else starts clean.",
    ),
    QA(q="Is there Slack, Teams or a mobile app?", a="Not today. The web app works on a phone."),
];

def:pub Faq -> JsxElement;
