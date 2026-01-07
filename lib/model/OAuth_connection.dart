class OAuthConnection {
  final Map<String, List<Map>> values = {};

  OAuthConnection.fromList(List<dynamic> connections) {
    for (var i = 0; i < connections.length; i++) {
      values[connections[i]["type"]] ??= [];
      values[connections[i]["type"]]?.add(connections[i]);
    }
  }
}
