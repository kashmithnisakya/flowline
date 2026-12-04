# Get started

From a clean machine to a running board in three commands.
Everything past that (sign-in providers, GitHub, the assistant) is optional
and switches on through environment variables.
{ .fl-lede }

## Prerequisites

| Need | Why |
| --- | --- |
| macOS or Linux with `bash` and `curl` | The neojac installer is a shell script that downloads a native binary |
| `git` | To clone the repo |
| Nothing else | `neojac` carries its own CPython and Node, and `neojac install` fetches the Python and npm packages `jac.toml` lists |

!!! tip "Optional credentials"

    None of these are needed to run the app. Each one lights up one feature.

    - `OPENAI_API_KEY` for the [assistant](../api/assistant.md)
    - A Google or GitHub OAuth client for [single sign-on](sso.md)
    - A GitHub App for the [GitHub integration](github-app.md)

## Quickstart

1.  **Install neojac**

    ```bash
    curl -fsSL https://github.com/jaseci-labs/neojac/releases/latest/download/install.sh \
      | bash -s -- --version 0.5.9
    ```

    `jac.toml` says which release line the project is written for
    (`neojac = "{{ jac_version }}"`), and CI formats, checks and builds with
    the exact release named by `NEOJAC_VERSION` in
    `.github/workflows/ci.yml`, so match that one locally.
    See [Install neojac](install-jac.md).

2.  **Clone and install dependencies**

    ```bash
    git clone https://github.com/kashmithnisakya/flowline.git
    cd flowline
    neojac install
    ```

3.  **Build and serve**

    ```bash
    neojac run flowline
    ```

    The first build compiles the server and bundles the client, then prints
    `listening on http://127.0.0.1:8000/`. Nothing has to be configured for a
    first run; [Configuration](configuration.md) lists what each environment
    variable switches on.

4.  **Sign up**

    Open <http://127.0.0.1:8000> and choose **Sign up**. The three-step setup
    names the workspace and its first project, adds people (or skips), and
    picks how work moves; the board then opens with a new task ready to type.

## Next steps

<div class="grid cards" markdown>

-   :material-console:{ .lg .middle } **[Run locally](run-locally.md)**

    Running the built program or working on it with rebuilds, the address,
    where the data is kept, and running on Postgres.

-   :material-tune-variant:{ .lg .middle } **[Configuration](configuration.md)**

    Every environment variable and every `jac.toml` table, with what each one
    changes.

-   :material-account-key-outline:{ .lg .middle } **[Single sign-on](sso.md)**

    Google and GitHub sign-in, and the callback URLs each provider needs.

-   :material-github:{ .lg .middle } **[Connect GitHub](github-app.md)**

    Create the GitHub App, set its webhook, and test deliveries locally.

</div>
