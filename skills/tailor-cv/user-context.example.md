# Tailor CV — user context (copy to `user-context.local.md`, which is gitignored)

- `<CV_ROOT>`: absolute path of the CV workspace (holds the guide, `master/`, `focus/`, `companies/`)
- `<CV_GUIDE>`: the living guide inside it that indexes every CV, its rules and logs (for example `CV-GUIDE.md`)
- `<TRACKER>`: the applications tracker file, relative to `<CV_ROOT>`
- `<EXPORT>`: command that exports an HTML CV to PDF; `<VERIFY>`: command that checks page count, links and expected text
- `<ANONYMIZE>`: how to produce the anonymous twin of a CV (script or function), if the workspace keeps one
