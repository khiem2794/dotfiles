pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons

Singleton {
  id: root

  property bool isLoaded: false
  readonly property string langCode: "en"
  // English date/number formats: use the system's regional variant (e.g. en-GB) when it has one
  readonly property var locale: Qt.locale(Qt.locale().uiLanguages.find(lang => lang.startsWith("en")) || "en")
  property var translations: ({})

  signal translationsLoaded

  // FileView to load the translation file
  property FileView translationFile: FileView {
    path: `${Quickshell.shellDir}/Assets/Translations/en.json`
    printErrors: false
    watchChanges: true
    onFileChanged: reload()
    onLoaded: {
      try {
        root.translations = JSON.parse(text());
        Logger.i("I18n", "Loaded translations");
      } catch (e) {
        Logger.e("I18n", `Failed to parse translation file: ${e}`);
      }
      root.isLoaded = true;
      root.translationsLoaded();
    }
    onLoadFailed: function (error) {
      Logger.e("I18n", `Failed to load translation file: ${error}`);
      // Still emit signal to unblock startup
      root.isLoaded = true;
      root.translationsLoaded();
    }
  }

  // -------------------------------------------
  // Check if a translation exists
  function hasTranslation(key) {
    if (!isLoaded)
      return false;

    const keys = key.split(".");
    var value = translations;

    for (var i = 0; i < keys.length; i++) {
      if (value && typeof value === "object" && keys[i] in value) {
        value = value[keys[i]];
      } else {
        return false;
      }
    }

    return typeof value === "string";
  }

  // -------------------------------------------
  // Main translation function
  function tr(key, interpolations) {
    if (typeof interpolations === "undefined")
      interpolations = {};

    if (!isLoaded) {
      //Logger.d("I18n", "Translations not loaded yet")
      return key;
    }

    // Navigate nested keys (e.g., "menu.file.open")
    const keys = key.split(".");

    var value = translations;
    var notFound = false;
    for (var i = 0; i < keys.length; i++) {
      if (value && typeof value === "object" && keys[i] in value) {
        value = value[keys[i]];
      } else {
        Logger.d("I18n", `Translation key "${key}" not found at part "${keys[i]}"`);
        Logger.d("I18n", `Available keys: ${Object.keys(value || {}).join(", ")}`);
        notFound = true;
        break;
      }
    }

    if (notFound) {
      return `!!${key}!!`;
    }

    if (typeof value !== "string") {
      Logger.d("I18n", `Translation key "${key}" is not a string`);
      return key;
    }

    // Handle interpolations (e.g., "Hello {name}!")
    var result = value;
    for (var placeholder in interpolations) {
      const regex = new RegExp(`\\{${placeholder}\\}`, 'g');
      result = result.replace(regex, interpolations[placeholder]);
    }

    return result;
  }

  // -------------------------------------------
  // Plural translation function
  function trp(key, count, interpolations) {
    if (typeof interpolations === "undefined") {
      interpolations = {};
    }

    // Use key for singular, key-plural for plural
    const realKey = count === 1 ? key : `${key}-plural`;

    // Merge interpolations with count
    var finalInterpolations = {
      "count": count
    };
    for (var prop in interpolations) {
      finalInterpolations[prop] = interpolations[prop];
    }

    return tr(realKey, finalInterpolations);
  }
}
