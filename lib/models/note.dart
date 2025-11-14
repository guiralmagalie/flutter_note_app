class Note {
  int? id;
  String titre;
  String contenu;

  Note({
    this.id,
    required this.titre,
    required this.contenu,
  });

  Note.sansId({
    required this.titre,
    required this.contenu,
  }) : id = null;

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'titre': titre,
      'contenu': contenu,
    };
  }

  factory Note.fromMap(Map<String, dynamic> map) {
    return Note(
      id: map['id'],
      titre: map['titre'],
      contenu: map['contenu'],
    );
  }

  @override
  String toString() {
    return 'Note{id: $id, titre: $titre, contenu: $contenu}';
  }
}