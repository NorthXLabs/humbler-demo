# Ollama setup for the optional Strands review

Ollama runs the review model on your machine. The static scans and behaviour tests
work without it. You can skip this setup and continue the
[demo walkthrough](README.md#3-ask-a-different-question).

## Install and start Ollama

- **macOS** — Install and open the Ollama app. Follow the app’s prompt if it offers
  to add the CLI. [Ollama for macOS](https://docs.ollama.com/macos)
- **Windows** — Run the installer and open Ollama. Use a new PowerShell window so
  the `ollama` command is available. [Ollama for Windows](https://docs.ollama.com/windows)
- **Linux** — Follow the install guide. If the service is stopped, run
  `ollama serve` in a separate terminal and leave it running. [Ollama for Linux](https://docs.ollama.com/linux)

## Download the walkthrough model

The walkthrough uses `qwen3.5:9b`. Allow several gigabytes for the download.
[Model information](https://ollama.com/library/qwen3.5%3A9b)

```sh
ollama pull qwen3.5:9b
ollama list
```

Once the model appears in the list, return to the
[optional review step](README.md#3-ask-a-different-question) and run the Humbler
commands from your demo checkout. The default Ollama provider connects to
`127.0.0.1:11434`.

If `ollama list` cannot connect, open the app or start the local service and retry.
If you already have another model with tool calling, you can pass its installed
name with `--model`.
