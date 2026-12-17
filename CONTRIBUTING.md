# Contributing

Thanks for your interest in Prompter. It is a small project and contributions are welcome.

## Getting set up

```bash
git clone https://github.com/<your-username>/prompter-macos.git
cd prompter-macos
./build.sh && ./build/Prompter
```

## Guidelines

- Keep the project to a single source file with no third-party dependencies unless there is a strong reason.
- Read [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md), especially the section on problems found during development, before changing window, sizing or timer code.
- Test manually: load a long script, let it loop, edit while playing, lock and unlock, resize, press Option+0, and open the control panel.
- Use British English in documentation and user-facing text (for example "colour", "behaviour", "initialise").
- Describe what you changed and what you tested in the pull request, including your macOS version.

## Reporting bugs

Please include your macOS version (`sw_vers`), Swift version (`swift --version`), what you did, what you expected and what happened. Screenshots help.
