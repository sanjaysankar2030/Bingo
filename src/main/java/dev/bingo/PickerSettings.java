package dev.bingo;

import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Properties;

final class PickerSettings {
    private static final String KEY = "bypassApprovals";
    private static final Path FILE = Path.of(System.getProperty("user.home"), ".bingo.properties");

    private PickerSettings() { }

    static boolean bypassApprovals() {
        Properties properties = load();
        return Boolean.parseBoolean(properties.getProperty(KEY, "false"));
    }

    static void setBypassApprovals(boolean enabled) {
        Properties properties = load();
        properties.setProperty(KEY, Boolean.toString(enabled));
        try {
            Files.createDirectories(FILE.getParent());
            try (OutputStream output = Files.newOutputStream(FILE)) {
                properties.store(output, "Bingo picker settings");
            }
        } catch (IOException e) {
            throw new IllegalStateException("could not save picker settings to " + FILE + ": " + e.getMessage(), e);
        }
    }

    private static Properties load() {
        Properties properties = new Properties();
        if (Files.isRegularFile(FILE)) {
            try (InputStream input = Files.newInputStream(FILE)) { properties.load(input); }
            catch (IOException e) { throw new IllegalStateException("could not read picker settings from " + FILE + ": " + e.getMessage(), e); }
        }
        return properties;
    }
}
