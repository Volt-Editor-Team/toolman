# Toolman

Toolman is developer tool manager created to automate the process of detection and installation of various executables, including those for programming languages, lsps, and package managers.

**important**

This project currently relies on https://github.com/Volt-Editor-Team/maple -- a clone of https://github.com/EmmaTheMartian/maple with improvements. In order to use/import this toolman, both toolman and Volts maple must be installed using v or cloned on the users local machine. As neither is register with VPM, github is used to install them.

```bash
# installation

v install --git https://github.com/Volt-Editor-Team/toolman
v install --git https://github.com/Volt-Editor-Team/maple
```

## Library/CLI

Toolman was originally designed to be used within the volt text editor (particularly as a foundation for lsp support); however a cli has been created to allow toolman to be used and tested from the terminal.

**library use**

```
// list exposed functions
v doc toolman.toolman.tool_detector

// example import
import toolman.toolman.tool_detector
```

**cli use**

```
v run toolman/cmd
```
