# web-agent-workspace-template

Reusable Docker Sandbox web-agent environment scaffold.

This repo contains the reusable development environment files extracted from
`escuela-brahmavidya-workspace`: Docker Sandbox template, Verdaccio config,
package lock/unlock helpers, tmux boot script, and the selected read-only
`open-design` skills used by the web design workflow.

## Sync into a website repo

From any website repository:

```bash
nix run github:nanonite/web-agent-workspace-template#sync -- .
```

Or from a local checkout:

```bash
/path/to/web-agent-workspace-template/scripts/sync-template.sh .
```

The sync copies scaffold files into the target repo. Review `git diff` before
committing.
