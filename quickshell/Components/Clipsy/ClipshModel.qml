pragma ComponentBehavior: Bound
import QtQuick
import Quickshell.Io

Item {
    id: root

    property var history: []
    property bool loading: false
    readonly property int count: history.length
    property var imageCache: ({})

    signal itemCopied(string entry)
    signal itemDeleted(string entry)
    signal wiped()
    signal error(string message)

    function shellQuote(value) {
        return "'" + String(value).replace(/'/g, "'\\''") + "'";
    }

    function fetchHistory() {
        loading = true;
        fetchProcess.output = "";
        fetchProcess.running = false;
        fetchProcess.command = ["sh", "-c", "command -v cliphist >/dev/null 2>&1 || exit 127; cliphist list | sed -n '1,25p'"];
        fetchProcess.running = true;
    }

    function copyItem(entry) {
        const mime = isImage(entry) ? " --type " + shellQuote(imageMimeType(entry)) : "";
        copyProcess.entry = entry;
        copyProcess.running = false;
        copyProcess.command = ["sh", "-c", "command -v cliphist >/dev/null 2>&1 && command -v wl-copy >/dev/null 2>&1 || exit 127; printf %s " + shellQuote(entry) + " | cliphist decode | wl-copy" + mime];
        copyProcess.running = true;
    }

    function deleteItem(entry) {
        deleteProcess.entry = entry;
        deleteProcess.running = false;
        deleteProcess.command = ["sh", "-c", "command -v cliphist >/dev/null 2>&1 || exit 127; printf %s " + shellQuote(entry) + " | cliphist delete"];
        deleteProcess.running = true;
    }

    function wipe() {
        wipeProcess.running = false;
        wipeProcess.command = ["sh", "-c", "command -v cliphist >/dev/null 2>&1 || exit 127; cliphist wipe"];
        wipeProcess.running = true;
    }

    function isImage(entry) {
        return entry.indexOf("[[ binary data") !== -1 && (entry.indexOf("jpeg") !== -1 || entry.indexOf("jpg") !== -1 || entry.indexOf("png") !== -1 || entry.indexOf("gif") !== -1 || entry.indexOf("webp") !== -1);
    }

    function imageMimeType(entry) {
        if (entry.indexOf("jpeg") !== -1 || entry.indexOf("jpg") !== -1)
            return "image/jpeg";
        if (entry.indexOf("png") !== -1)
            return "image/png";
        if (entry.indexOf("gif") !== -1)
            return "image/gif";
        if (entry.indexOf("webp") !== -1)
            return "image/webp";
        return "image/jpeg";
    }

    function previewText(entry, maxLen) {
        const limit = maxLen || 80;
        const tab = entry.indexOf("\t");
        let text = tab >= 0 ? entry.slice(tab + 1) : entry;
        text = text.trim();
        return text.length > limit ? text.slice(0, limit) + "..." : text;
    }

    function tempImagePath(entry) {
        return "";
    }

    Process {
        id: fetchProcess
        property string output: ""
        stdout: SplitParser {
            onRead: data => fetchProcess.output += data + "\n"
        }
        onExited: exitCode => {
            root.loading = false;
            if (exitCode === 0) {
                root.history = fetchProcess.output.split("\n").filter(line => line.trim().length > 0);
            } else {
                root.history = [];
                root.error("cliphist is unavailable");
            }
        }
    }

    Process {
        id: copyProcess
        property string entry: ""
        onExited: exitCode => {
            if (exitCode === 0) {
                root.itemCopied(entry);
            } else {
                root.error("failed to copy clipboard item");
            }
        }
    }

    Process {
        id: deleteProcess
        property string entry: ""
        onExited: exitCode => {
            if (exitCode === 0) {
                root.history = root.history.filter(item => item !== entry);
                root.itemDeleted(entry);
            } else {
                root.error("failed to delete clipboard item");
            }
        }
    }

    Process {
        id: wipeProcess
        onExited: exitCode => {
            if (exitCode === 0) {
                root.history = [];
                root.imageCache = {};
                root.wiped();
            } else {
                root.error("failed to wipe clipboard history");
            }
        }
    }
}
