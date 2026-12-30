# Maintenance notes

## Profile layout

The platform guides now link to standalone startup files. Edit the profile itself and run the [checks](../README.md#checks) before committing. The Windows profile preserves an existing Python launcher, returns objects from `ll` and leaves the screen intact on startup. Linux upgrade shortcuts no longer automatically accept package changes or run automatic removals.

## OneDrive folder repair

The [historical Windows script](https://github.com/RyanEric007/EverydayConfigs/blob/5ed987b986cc064d673fafd1e2ab2b7388b67ee3/Windows/FkOneDrive.ps1) has been retired. It moved files from multiple sync roots, changed registry settings and restarted Explorer. Do not run it as a login script. Existing local copies are unaffected by this repository change.
