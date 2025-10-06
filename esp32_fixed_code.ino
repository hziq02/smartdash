#include <WiFi.h>
#include <Wire.h>
#include <DHT.h>
#include <SensirionI2cScd4x.h>
#include <FirebaseESP32.h>

const char* ssid = "ziq";
const char* password = "12345678";

#define API_KEY "AIzaSyCmF_952V5H7dCPLCa17mVEsL2ZkvIUCDg"
#define DATABASE_URL "https://iot-co2-monitor-default-rtdb.asia-southeast1.firebasedatabase.app/"
#define USER_EMAIL "haziq@gmail.com"
#define USER_PASSWORD "haziq123"

FirebaseData fbdo;
FirebaseAuth auth;
FirebaseConfig config;

#define DHTPIN 15
#define DHTTYPE DHT22
DHT dht(DHTPIN, DHTTYPE);
SensirionI2cScd4x scd4x;

unsigned long lastRead = 0;
unsigned long lastCheck = 0;
const unsigned long READ_INTERVAL = 300000;
const unsigned long CHECK_INTERVAL = 5000;

int errorCount = 0;
const int MAX_ERRORS = 3;

void setup() {
  Serial.begin(115200);
  delay(2000);
  Serial.println("Starting...");
  
  Wire.begin(12, 14);
  dht.begin();
  
  WiFi.begin(ssid, password);
  int attempts = 0;
  while (WiFi.status() != WL_CONNECTED && attempts < 30) {
    delay(1000);
    Serial.print(".");
    attempts++;
  }
  
  if (WiFi.status() != WL_CONNECTED) {
    Serial.println("WiFi failed");
    ESP.restart();
  }
  Serial.println("WiFi OK");
  
  config.api_key = API_KEY;
  auth.user.email = USER_EMAIL;
  auth.user.password = USER_PASSWORD;
  config.database_url = DATABASE_URL;
  config.timeout.serverResponse = 15000;
  config.timeout.socketConnection = 10000;
  
  Firebase.begin(&config, &auth);
  Firebase.reconnectWiFi(true);
  
  attempts = 0;
  while (!Firebase.ready() && attempts < 30) {
    delay(1000);
    Serial.print(".");
    attempts++;
  }
  
  if (!Firebase.ready()) {
    Serial.println("Firebase failed");
    ESP.restart();
  }
  Serial.println("Firebase OK");
  
  scd4x.begin(Wire, 0x62);
  scd4x.stopPeriodicMeasurement();
  delay(500);
  uint16_t error = scd4x.startPeriodicMeasurement();
  
  if (error) {
    Serial.println("SCD41 failed");
  } else {
    Serial.println("SCD41 OK");
  }
  
  configTime(0, 0, "pool.ntp.org");
  Serial.println("Ready");
}

void loop() {
  if (millis() - lastCheck >= CHECK_INTERVAL) {
    checkRefreshRequests();
    lastCheck = millis();
  }
  
  if (millis() - lastRead >= READ_INTERVAL) {
    readAndUploadSensors("auto");
    lastRead = millis();
  }
  
  if (WiFi.status() != WL_CONNECTED) {
    Serial.println("WiFi lost");
    WiFi.reconnect();
  }
  
  delay(1000);
}

void checkRefreshRequests() {
  if (!Firebase.ready()) return;
  
  if (Firebase.getJSON(fbdo, "/refresh_requests")) {
    FirebaseJson &json = fbdo.jsonObject();
    FirebaseJsonData jsonData;
    
    size_t len = json.iteratorBegin();
    String key, value = "";
    int type = 0;
    
    for (size_t i = 0; i < len; i++) {
      json.iteratorGet(i, type, key, value);
      
      FirebaseJson requestJson;
      requestJson.setJsonData(value);
      
      String status = "";
      requestJson.get(jsonData, "s");
      if (jsonData.stringValue == "") {
        requestJson.get(jsonData, "status");
      }
      
      if (jsonData.stringValue == "pending") {
        String requestId = "";
        requestJson.get(jsonData, "id");
        requestId = jsonData.stringValue;
        
        Serial.println("Processing: " + requestId);
        
        if (readAndUploadSensors("manual")) {
          String path = "/refresh_requests/" + requestId;
          FirebaseJson updateJson;
          updateJson.set("s", "completed");
          updateJson.set("c", String(millis()));
          
          if (Firebase.updateNode(fbdo, path.c_str(), updateJson)) {
            Serial.println("Completed: " + requestId);
            errorCount = 0;
          } else {
            Serial.println("Update failed");
            errorCount++;
          }
        } else {
          String path = "/refresh_requests/" + requestId;
          FirebaseJson updateJson;
          updateJson.set("s", "failed");
          updateJson.set("e", "sensor_error");
          
          Firebase.updateNode(fbdo, path.c_str(), updateJson);
          errorCount++;
        }
        
        break;
      }
    }
    json.iteratorEnd();
    
    if (errorCount >= MAX_ERRORS) {
      Serial.println("Too many errors");
      ESP.restart();
    }
  }
}

bool readAndUploadSensors(String source) {
  Serial.printf("Reading sensors (%s)\n", source.c_str());
  
  float temp = dht.readTemperature();
  float hum = dht.readHumidity();
  
  if (isnan(temp) || isnan(hum)) {
    Serial.println("DHT22 error");
    return false;
  }
  
  bool dataReady = false;
  uint16_t error = scd4x.getDataReadyStatus(dataReady);
  
  float co2 = -1;
  if (!error && dataReady) {
    uint16_t co2Raw;
    float tempSCD, humSCD;
    error = scd4x.readMeasurement(co2Raw, tempSCD, humSCD);
    if (!error) {
      co2 = co2Raw;
    } else {
      Serial.println("SCD41 error");
      return false;
    }
  } else {
    Serial.println("SCD41 not ready");
    return false;
  }
  
  time_t now = time(nullptr);
  struct tm *timeinfo = localtime(&now);
  char timestamp[20];
  strftime(timestamp, sizeof(timestamp), "%Y%m%d%H%M%S", timeinfo);
  
  String path = "/sensor_data/" + String(timestamp);
  
  FirebaseJson json;
  json.set("temperature", temp);
  json.set("humidity", hum);
  json.set("co2", co2);
  
  int retries = 0;
  bool success = false;
  
  while (!success && retries < 3) {
    if (Firebase.setJSON(fbdo, path.c_str(), json)) {
      success = true;
      Serial.printf("Data sent: %s\n", timestamp);
      Serial.printf("T:%.1f H:%.1f C:%.0f\n", temp, hum, co2);
      errorCount = 0;
    } else {
      retries++;
      Serial.printf("Upload failed (%d/3)\n", retries);
      delay(2000);
    }
  }
  
  if (!success) {
    errorCount++;
    Serial.println("Upload failed");
  }
  
  return success;
} 