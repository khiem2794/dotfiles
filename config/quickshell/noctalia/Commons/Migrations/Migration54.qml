import QtQuick

QtObject {
  id: root

  // The weather card was removed: drop it from the saved panel cards
  function migrate(adapter, logger, rawJson) {
    logger.i("Settings", "Migrating settings to v54");

    for (const section of ["controlCenter", "calendar"]) {
      const cards = rawJson?.[section]?.cards;
      if (Array.isArray(cards) && cards.some(card => card.id === "weather-card")) {
        adapter[section].cards = cards.filter(card => card.id !== "weather-card");
      }
    }

    return true;
  }
}
