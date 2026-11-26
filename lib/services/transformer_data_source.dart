import '../models/transformer_model.dart';

/// Abstract data source for transformer telemetry.
///
/// Future ESP32 / MQTT / cloud implementations can implement this interface
/// and replace [MockTransformerDataSource] without changing the UI layer.
abstract class TransformerDataSource {
  Stream<List<TransformerModel>> get transformerStream;

  List<TransformerModel> get currentTransformers;

  bool get isRunning;

  void start();

  void pause();

  void resume();

  void reset();

  void triggerHighVoltageScenario(String transformerId);

  void triggerLowOilScenario(String transformerId);

  void restoreHealthyCondition(String transformerId);

  void completeOilMaintenance(String transformerId);

  void dispose();
}
