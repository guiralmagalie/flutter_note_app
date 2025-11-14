import 'package:flutter/material.dart';
import 'models/note.dart';
import 'db/database_manager.dart';
import 'login_page.dart';

class NotesInterface extends StatefulWidget {
  const NotesInterface({super.key});

  @override
  State<NotesInterface> createState() => _NotesInterfaceState();
}

class _NotesInterfaceState extends State<NotesInterface> {
  // Contrôleurs
  final TextEditingController _titreController = TextEditingController();
  final TextEditingController _contenuController = TextEditingController();

  // Liste des notes
  List<Note> _notes = [];

  bool _afficherFormulaire = false;

  // Instance DB
  final DatabaseManager _dbManager = DatabaseManager.instance;

  @override
  void initState() {
    super.initState();
    _chargerNotes();
  }

  Future<void> _chargerNotes() async {
    final notes = await _dbManager.getAllNotes();
    setState(() {
      _notes = notes;
    });
  }

  // Ajouter une note
  Future<void> _ajouterNote() async {
    if (_titreController.text.isEmpty || _contenuController.text.isEmpty) {
      _afficherMessage('Veuillez remplir tous les champs');
      return;
    }

    final nouvelleNote = Note.sansId(
      titre: _titreController.text,
      contenu: _contenuController.text,
    );

    await _dbManager.insertNote(nouvelleNote);

    // Reset champs
    _titreController.clear();
    _contenuController.clear();

    // Recharger
    await _chargerNotes();

    setState(() {
      _afficherFormulaire = false;
    });

    _afficherMessage('Note ajoutée avec succès');
  }

  // Modifier une note
  Future<void> _modifierNote(Note note) async {
    final titreController = TextEditingController(text: note.titre);
    final contenuController = TextEditingController(text: note.contenu);

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Modifier la note'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titreController,
                decoration: const InputDecoration(labelText: 'Titre'),
              ),
              TextField(
                controller: contenuController,
                decoration: const InputDecoration(labelText: 'Contenu'),
                maxLines: 4,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (titreController.text.isEmpty || contenuController.text.isEmpty) {
                _afficherMessage('Veuillez remplir tous les champs');
                return;
              }

              final noteModifie = Note(
                id: note.id,
                titre: titreController.text,
                contenu: contenuController.text,
              );

              await _dbManager.updateNote(noteModifie);
              await _chargerNotes();

              if (!mounted) return;
              Navigator.of(context).pop();
              _afficherMessage('Note modifiée avec succès');
            },
            child: const Text('Sauvegarder'),
          ),
        ],
      ),
    );
  }

  // Supprimer une note
  Future<void> _supprimerNote(Note note) async {
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: Text('Êtes-vous sûr de vouloir supprimer la note "${note.titre}" ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              await _dbManager.deleteNote(note.id!);
              await _chargerNotes();

              if (!mounted) return;
              Navigator.of(context).pop();
              _afficherMessage('Note supprimée avec succès');
            },
            child: const Text('Supprimer', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _afficherMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestion des notes'),
        backgroundColor: Color(0xFF00897B),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            onPressed: _logout,
            tooltip: "Se déconnecter",
          )
        ],
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor:Color(0xFF00897B),
        onPressed: () {
          setState(() {
            _afficherFormulaire = true;
          });
        },
        child: const Icon(Icons.add),
      ),

      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: _afficherFormulaire
            ? _buildFormulaire()     
            : _buildListeNotes(),  
      ),
    );
  }

  Widget _buildFormulaire() {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _titreController,
              decoration: const InputDecoration(
                labelText: 'Titre',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _contenuController,
              decoration: const InputDecoration(
                labelText: 'Contenu',
                border: OutlineInputBorder(),
              ),
              maxLines: 4,
            ),
            const SizedBox(height: 20),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                OutlinedButton(
                  onPressed: () {
                    setState(() {
                      _afficherFormulaire = false;
                    });
                  },
                  child: const Text('Annuler'),
                ),
                ElevatedButton.icon(
                  onPressed: _ajouterNote,
                  icon: const Icon(Icons.save),
                  label: const Text('Enregistrer'),
                  style: ElevatedButton.styleFrom(backgroundColor: Color(0xFF00897B)),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _buildListeNotes() {
    return _notes.isEmpty
        ? const Center(
            child: Text(
              'Aucune note enregistrée',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          )
        : ListView.builder(
            itemCount: _notes.length,
            itemBuilder: (context, index) {
              final note = _notes[index];
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 4),
                child: ListTile(
                  title: Text(
                    note.titre,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(note.contenu),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () => _modifierNote(note),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _supprimerNote(note),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
  }

  @override
  void dispose() {
    _titreController.dispose();
    _contenuController.dispose();
    super.dispose();
  }

  void _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Déconnexion"),
        content: const Text("Voulez-vous vraiment vous déconnecter ?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Annuler"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Oui, déconnecter"),
          ),
        ],
      ),
    );

    if (confirm == true) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginPage()),
        (route) => false,
      );
    }
  }
}
