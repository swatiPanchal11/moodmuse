import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'package:googleapis/dialogflow/v2.dart' as df;
import 'package:googleapis_auth/auth_io.dart' as auth;
import 'package:http/http.dart' as http;

class DialogflowService {
  late df.ProjectsAgentSessionsResource _sessions;
  late auth.AutoRefreshingAuthClient _client;
  late String _projectId;
  bool _initialized = false;

  /// ✅ Initialize Dialogflow service
  Future<void> initialize() async {
    if (_initialized) return;

    // Load your service account JSON from assets
    final serviceAccountJson =
    await rootBundle.loadString('assets/credentials/jokes-kscv-f86404cc1cfe.json');
    final serviceAccountMap = json.decode(serviceAccountJson);

    // Create credentials
    final credentials = auth.ServiceAccountCredentials.fromJson(serviceAccountMap);

    // Authenticate
    final scopes = ['https://www.googleapis.com/auth/cloud-platform'];
    _client = await auth.clientViaServiceAccount(credentials, scopes);

    // Extract project ID directly from JSON
    _projectId = serviceAccountMap['project_id'];

    // Initialize sessions resource
    final dialogflowApi = df.DialogflowApi(_client);
    _sessions = dialogflowApi.projects.agent.sessions;

    _initialized = true;
    print('[DialogflowService] ✅ Initialized with project $_projectId');
  }

  /// ✅ Send message and get bot reply
  Future<String?> getBotReply(String query) async {
    if (!_initialized) {
      throw Exception("DialogflowService not initialized. Call initialize() first.");
    }

    // Create a unique session ID per message
    final sessionId = DateTime.now().millisecondsSinceEpoch.toString();
    final sessionPath = "projects/$_projectId/agent/sessions/$sessionId";

    // Build request
    final request = df.GoogleCloudDialogflowV2DetectIntentRequest(
      queryInput: df.GoogleCloudDialogflowV2QueryInput(
        text: df.GoogleCloudDialogflowV2TextInput(
          text: query,
          languageCode: 'en',
        ),
      ),
    );

    // Send request
    final response = await _sessions.detectIntent(request, sessionPath);

    // Return bot reply
    return response.queryResult?.fulfillmentText ?? "🤖 I didn't understand that.";
  }
}
