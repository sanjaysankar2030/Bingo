package dev.bingo;

import java.nio.charset.StandardCharsets;
import java.nio.file.*;
import java.util.*;

public final class BindingInstaller {
    static final String BEGIN = "# >>> bingo >>>";
    static final String END = "# <<< bingo <<<";
    private static final String LEGACY_BEGIN = "# >>> ocmodel >>>";
    private static final String LEGACY_END = "# <<< ocmodel <<<";
    private final Config config;
    private final Psmux psmux;

    public BindingInstaller(Config config, Psmux psmux) { this.config = config; this.psmux = psmux; }

    public void install() throws Exception {
        Path path = configFile();
        Path pluginConfig = pluginDirectory().resolve("bingo").resolve("plugin.conf");
        String old = Files.exists(path) ? Files.readString(path) : "";
        if (Config.isWindows()) {
            Files.createDirectories(pluginConfig.getParent());
            Files.writeString(pluginConfig, pluginConfig(), StandardCharsets.UTF_8);
        }
        String block = block();
        // The previous Go launcher installed a separate ocmodel block. Replace
        // that block during migration so its stale executable path cannot keep
        // being invoked by the same prefix binding.
        int begin = old.indexOf(BEGIN), end = old.indexOf(END);
        if (begin < 0 || end <= begin) {
            begin = old.indexOf(LEGACY_BEGIN);
            end = old.indexOf(LEGACY_END);
        }
        String updated;
        if (begin >= 0 && end > begin) {
            end += old.startsWith(LEGACY_BEGIN, begin) ? LEGACY_END.length() : END.length();
            if (end < old.length() && old.charAt(end) == '\r') end++;
            if (end < old.length() && old.charAt(end) == '\n') end++;
            updated = old.substring(0, begin) + block + old.substring(end);
        } else updated = old + (old.isEmpty() || old.endsWith("\n") ? "" : "\n") + (old.isEmpty() ? "" : "\n") + block;
        Files.createDirectories(path.toAbsolutePath().getParent());
        Files.writeString(path, updated, StandardCharsets.UTF_8);
        System.out.println("installed prefix+" + config.key + " in " + path);
        try { psmux.runSource(path); } catch (Exception e) { System.err.println("bingo: could not apply binding live: " + e.getMessage()); }
    }

    public void uninstall() throws Exception {
        Path path = configFile();
        Path plugin = pluginDirectory().resolve("bingo");
        Path pluginConfig = plugin.resolve("plugin.conf");
        if (Files.exists(pluginConfig)) {
            String contents = Files.readString(pluginConfig);
            java.util.regex.Matcher prefix = java.util.regex.Pattern
                    .compile("(?m)^bind-key -T prefix ([^\\s]+)").matcher(contents);
            try { if (prefix.find()) psmux.unbindKey("-T", "prefix", prefix.group(1)); } catch (Exception ignored) { }
            if (contents.contains("bind-key -n F8")) {
                try { psmux.unbindKey("-n", "F8"); } catch (Exception ignored) { }
            }
        }
        if (Files.exists(path)) {
            String old = Files.readString(path);
            int begin = old.indexOf(BEGIN), end = old.indexOf(END);
            if (begin >= 0 && end > begin) {
                end += END.length();
                if (end < old.length() && old.charAt(end) == '\r') end++;
                if (end < old.length() && old.charAt(end) == '\n') end++;
                Files.writeString(path, old.substring(0, begin) + old.substring(end), StandardCharsets.UTF_8);
            }
        }
        Files.deleteIfExists(pluginConfig);
        try { Files.deleteIfExists(plugin); } catch (DirectoryNotEmptyException ignored) { }
        try { psmux.runSource(path); } catch (Exception ignored) { }
        System.out.println("removed Bingo's psmux integration");
    }

    private Path pluginDirectory() {
        String xdg = System.getenv("XDG_CONFIG_HOME");
        Path configHome = xdg == null || xdg.isBlank()
                ? Path.of(System.getProperty("user.home")).resolve(".psmux")
                : Path.of(xdg).resolve("psmux");
        return configHome.resolve("plugins");
    }

    private Path configFile() {
        String explicit = System.getenv("PSMUX_CONFIG"); if (explicit != null && !explicit.isBlank()) return Path.of(explicit);
        Path home = Path.of(System.getProperty("user.home"));
        if (Config.isWindows()) {
            for (Path candidate : List.of(home.resolve(".psmux.conf"), home.resolve(".psmuxrc"), home.resolve(".tmux.conf"), home.resolve(".config/psmux/psmux.conf")))
                if (Files.exists(candidate)) return candidate;
            return home.resolve(".psmux.conf");
        }
        for (Path candidate : List.of(home.resolve(".tmux.conf"), home.resolve(".config/tmux/tmux.conf"))) if (Files.exists(candidate)) return candidate;
        return home.resolve(".tmux.conf");
    }

    private String block() {
        if (Config.isWindows()) return String.join("\n", BEGIN, "set -g @plugin 'bingo'", END, "");
        return String.join("\n", BEGIN, "set-option -g renumber-windows on", "set-option -g extended-keys on",
                "set-option -g mouse on", "# prefix+" + config.key + ": pick a model",
                binding("bind-key -T prefix " + config.key),
                "# F8: open Bingo from full-screen agent applications", binding("bind-key -n F8"), END, "");
    }

    private String pluginConfig() {
        return String.join("\n", "set-option -g renumber-windows on", "set-option -g extended-keys on",
                "set-option -g mouse on", "# prefix+" + config.key + ": pick a model",
                binding("bind-key -T prefix " + config.key),
                "# F8: open Bingo from full-screen agent applications", binding("bind-key -n F8"), "");
    }

    private String binding(String bind) {
        List<String> mavenArgs = Main.appInvocation(config, config.forwardedArgs("pick", false));
        String command;
        if (!System.getProperty("jpackage.app-path", "").isBlank()) {
            command = String.join(" ", mavenArgs.stream().map(BindingInstaller::quoteConfig).toList());
        } else if (Config.isWindows()) {
            // psmux executes multiple tokens after `--` directly. Start
            // PowerShell explicitly because mvn.cmd cannot be CreateProcessW'd
            // as an executable. Pass Maven's complete exec.args value as one
            // PowerShell argument instead of nesting shell quoting layers.
            String script = "& " + mavenArgs.stream().map(BindingInstaller::powerShellQuote)
                    .reduce((a, b) -> a + " " + b).orElse("");
            command = "powershell.exe -NoLogo -NoProfile -Command " + quoteConfig(script);
        } else {
            command = shellJoin(mavenArgs);
        }
        return bind + " new-window -n bingo -c '#{pane_current_path}' -- " + command;
    }

    private static String shellJoin(List<String> args) {
        return String.join(" ", args.stream().map(BindingInstaller::shellQuote).toList());
    }
    private static String shellQuote(String value) {
        if (Config.isWindows()) return "'" + value.replace("'", "''") + "'";
        return "'" + value.replace("'", "'\\''") + "'";
    }
    private static String powerShellQuote(String value) { return "'" + value.replace("'", "''") + "'"; }
    private static String quoteExecArg(String value) {
        if (value.matches("[^\\s\"]+")) return value;
        return "\"" + value.replace("\\", "\\\\").replace("\"", "\\\"") + "\"";
    }
    private static String quoteConfig(String value) { return "\"" + value.replace("\\", "/").replace("\"", "\\\"") + "\""; }
}
