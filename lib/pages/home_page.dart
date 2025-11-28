import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:notez_app/services/firestore.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // FIRESTORE SERVICE INSTANCE
  final FirestoreService firestoreService = FirestoreService();

  // TEXT EDITING CONTROLLER FOR ADDING A NEW NOTE
  final TextEditingController textController = TextEditingController();

  // OPEN A DIALOG BOX TO ADD A NEW NOTE
  void openNoteBox(String? docID) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Add a new note"),
        // TEXT FIELD TO ADD A NEW NOTE
        content: TextField(
          controller: textController,
          decoration: const InputDecoration(hintText: "Enter your note here"),
          autofocus: true,
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              // ADD NOTE TO FIRESTORE
              if (docID == null) {
                firestoreService.addNote(textController.text);
              }
              // UPDATE NOTE IN FIRESTORE
              else {
                firestoreService.updateNote(docID, textController.text);
              }
              // CLEAR THE TEXT FIELD
              textController.clear();
              // CLOSE THE DIALOG BOX
              Navigator.pop(context);
            },
            child: const Text("Add"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Notes"), centerTitle: true),
      floatingActionButton: FloatingActionButton(
        onPressed: () => openNoteBox(null),
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirestoreService().getNotesStream(),
        builder: (context, snapshot) {
          // IF WE HAVE DATE, GET ALL THE DOCS
          if (snapshot.hasData) {
            List notesList = snapshot.data!.docs;

            // DISPLAY THE NOTES IN A LIST VIEW
            return ListView.builder(
              itemCount: notesList.length,
              itemBuilder: (context, index) {
                // GET EACH INDIVIDUAL DOC
                DocumentSnapshot document = notesList[index];
                String docID = document.id;

                // GET NOTE FROM EACH DOC
                Map<String, dynamic> data =
                    document.data() as Map<String, dynamic>;
                String noteText = data['note'];

                // DISPLAY EACH NOTE IN A LIST TILE
                return ListTile(
                  title: Text(noteText),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // UPDATE NOTE BUTTON
                      IconButton(
                        onPressed: () => openNoteBox(docID),
                        icon: Icon(Icons.edit),
                      ),
                      // DELETE NOTE BUTTON
                      IconButton(
                        onPressed: () => firestoreService.deleteNote(docID),
                        icon: Icon(Icons.delete),
                      ),
                    ],
                  ),
                );
              },
            );
          }
          // IF WE DON'T HAVE DATA, RETURN NOTHING
          else {
            return const Center(child: Text("No notes available"));
          }
        },
      ),
    );
  }
}
