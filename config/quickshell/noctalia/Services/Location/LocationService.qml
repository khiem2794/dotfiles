pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons

// Turns the location name into coordinates, and fetches sunrise/sunset times when dark mode follows them.
Singleton {
  id: root

  property string locationFile: Settings.cacheDir + "location.json"
  readonly property int sunTimesUpdateFrequency: 6 * 60 * 60 // 6 hours expressed in seconds
  readonly property bool followsSun: Settings.data.colorSchemes.schedulingMode == "location"
  property bool isFetching: false

  readonly property alias data: adapter

  // Stable UI properties - only updated when location is successfully geocoded
  property bool coordinatesReady: false
  property string stableLatitude: ""
  property string stableLongitude: ""
  property string stableName: ""

  FileView {
    id: locationFileView
    path: locationFile
    printErrors: false
    onAdapterUpdated: saveTimer.start()
    onLoaded: {
      Logger.d("Location", "Loaded cached data");
      if (adapter.latitude !== "" && adapter.longitude !== "") {
        root.stableLatitude = adapter.latitude;
        root.stableLongitude = adapter.longitude;
        root.stableName = adapter.name;
        root.coordinatesReady = true;
        Logger.i("Location", "Coordinates ready");
      }
      update();
    }
    onLoadFailed: function (error) {
      update();
    }

    JsonAdapter {
      id: adapter
      property string latitude: ""
      property string longitude: ""
      property string name: ""
      property int sunTimesLastFetch: 0
      property var sunTimes: null // { sunrise: [...], sunset: [...] }, one entry per day
    }
  }

  // Formatted coordinates for UI display
  readonly property string displayCoordinates: {
    if (!root.coordinatesReady || root.stableLatitude === "" || root.stableLongitude === "") {
      return "";
    }
    const lat = parseFloat(root.stableLatitude).toFixed(4);
    const lon = parseFloat(root.stableLongitude).toFixed(4);
    return `${lat}, ${lon}`;
  }

  // Update timer runs while something depends on the location
  Timer {
    id: updateTimer
    interval: 20 * 1000
    running: root.followsSun || (Settings.data.nightLight.enabled && Settings.data.nightLight.autoSchedule)
    repeat: true
    onTriggered: {
      update();
    }
  }

  onFollowsSunChanged: {
    if (followsSun && locationFileView.loaded) {
      update();
    }
  }

  Timer {
    id: saveTimer
    running: false
    interval: 1000
    onTriggered: locationFileView.writeAdapter()
  }

  function init() {
    Logger.i("Location", "Service started");
  }

  function resetLocation() {
    Logger.i("Location", "Resetting location data");

    root.coordinatesReady = false;
    root.stableLatitude = "";
    root.stableLongitude = "";
    root.stableName = "";

    adapter.latitude = "";
    adapter.longitude = "";
    adapter.name = "";
    adapter.sunTimesLastFetch = 0;
    adapter.sunTimes = null;
    update();
  }

  // Main update function - geocodes location if needed, then fetches sun times if needed
  function update() {
    updateLocation();

    if (root.followsSun) {
      updateSunTimes();
    }
  }

  function updateLocation() {
    const locationChanged = adapter.name !== Settings.data.location.name;
    const needsGeocoding = (adapter.latitude === "") || (adapter.longitude === "") || locationChanged;

    if (!needsGeocoding) {
      return;
    }

    if (isFetching) {
      Logger.w("Location", "Location update already in progress");
      return;
    }

    isFetching = true;

    if (locationChanged) {
      root.coordinatesReady = false;
      Logger.d("Location", "Location changed from", adapter.name, "to", Settings.data.location.name);
    }

    geocodeLocation(Settings.data.location.name, function (latitude, longitude, name, country) {
      Logger.d("Location", "Geocoded", Settings.data.location.name, "to:", latitude, "/", longitude);

      adapter.name = Settings.data.location.name;
      adapter.latitude = latitude.toString();
      adapter.longitude = longitude.toString();
      root.stableLatitude = adapter.latitude;
      root.stableLongitude = adapter.longitude;
      root.stableName = `${name}, ${country}`;
      root.coordinatesReady = true;

      isFetching = false;
      Logger.i("Location", "Coordinates ready");

      if (root.followsSun) {
        updateSunTimes();
      }
    }, errorCallback);
  }

  function updateSunTimes() {
    if (isFetching || adapter.latitude === "" || adapter.longitude === "") {
      return;
    }

    if (adapter.sunTimes === null || Time.timestamp >= adapter.sunTimesLastFetch + sunTimesUpdateFrequency) {
      isFetching = true;
      fetchSunTimes(adapter.latitude, adapter.longitude, errorCallback);
    }
  }

  // Query geocoding API to convert location name to coordinates
  function geocodeLocation(locationName, callback, errorCallback) {
    Logger.d("Location", "Geocoding location name");
    var geoUrl = "https://api.noctalia.dev/geocode?city=" + encodeURIComponent(locationName);
    var xhr = new XMLHttpRequest();
    xhr.onreadystatechange = function () {
      if (xhr.readyState === XMLHttpRequest.DONE) {
        if (xhr.status === 200) {
          try {
            var geoData = JSON.parse(xhr.responseText);
            if (geoData.lat != null) {
              callback(geoData.lat, geoData.lng, geoData.name, geoData.country);
            } else {
              errorCallback("Location", "could not resolve location name");
            }
          } catch (e) {
            errorCallback("Location", "Failed to parse geocoding data: " + e);
          }
        } else {
          errorCallback("Location", "Geocoding error: " + xhr.status);
        }
      }
    };
    xhr.open("GET", geoUrl);
    xhr.send();
  }

  // Fetch a week of sunrise and sunset times from Open-Meteo
  function fetchSunTimes(latitude, longitude, errorCallback) {
    Logger.d("Location", "Fetching sun times from api.open-meteo.com");
    var url = "https://api.open-meteo.com/v1/forecast?latitude=" + latitude + "&longitude=" + longitude + "&daily=sunset,sunrise&timezone=auto";
    var xhr = new XMLHttpRequest();
    xhr.onreadystatechange = function () {
      if (xhr.readyState === XMLHttpRequest.DONE) {
        if (xhr.status === 200) {
          try {
            var daily = JSON.parse(xhr.responseText).daily;
            adapter.sunTimesLastFetch = Time.timestamp;
            adapter.sunTimes = {
              "sunrise": daily.sunrise,
              "sunset": daily.sunset
            };
            isFetching = false;
          } catch (e) {
            errorCallback("Location", "Failed to parse sun times");
          }
        } else {
          errorCallback("Location", "Sun times fetch error: " + xhr.status);
        }
      }
    };
    xhr.open("GET", url);
    xhr.send();
  }

  // --------------------------------
  function errorCallback(module, message) {
    Logger.e(module, message);
    isFetching = false;
  }
}
