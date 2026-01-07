class WorkspacePermission {
  final bool read;
  final bool create;
  final bool update;
  final bool delete;

  WorkspacePermission({
    this.create = false,
    this.read = false,
    this.update = false,
    this.delete = false,
  });

  WorkspacePermission.fromMap(Map map)
      : create = map["create"] ?? false,
        read = map["read"] ?? false,
        update = map["update"] ?? false,
        delete = map["delete"] ?? false;
}
