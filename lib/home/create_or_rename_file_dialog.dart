import 'package:flutter/material.dart';

import '../file_services/file_services.dart';

class CreateOrRenameFileDialog extends StatefulWidget {
  const CreateOrRenameFileDialog({super.key,required this.currentLocation, this.oldFileName,});
  final String currentLocation;
  final String? oldFileName;


  @override
  State<CreateOrRenameFileDialog> createState() => _CreateOrRenameFileDialogState();
}

class _CreateOrRenameFileDialogState extends State<CreateOrRenameFileDialog> {
  final FileServices _fileServices = FileServices();
  TextEditingController newFile = TextEditingController();

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    if (widget.oldFileName != null) {
      newFile.text = widget.oldFileName!;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text("Create New File"),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text("Enter new file name"),
          SizedBox(height: 8),
          TextField(
            onChanged: (String str){
              setState(() {
              });
            },
            controller: newFile,
            decoration: InputDecoration(
              isDense: true,
              border: OutlineInputBorder(),
              labelText: "File Name",
            ),
          ),
        ],
      ),
      actions: [
        OutlinedButton(
          onPressed: () {
            Navigator.pop(context);
          },
          child: Text('Cancel'),
        ),
        FilledButton(
          onPressed: newFile.text.trim().isEmpty
              ? null
              : () async{
           if(widget.oldFileName == null){
             await _fileServices.writeFile(
               '${widget.currentLocation}/${newFile.text}',
               "",
               status: (String status) {
                 ScaffoldMessenger.of(
                   context,
                 ).showSnackBar(SnackBar(content: Text(status)));
               },
             );
           }else {
             try {
               String oldFileLocation =
                   "${widget.currentLocation}${widget.oldFileName}";
               String newFileLocation =
                   "${widget.currentLocation}${newFile.text}";
               _fileServices.renameFile(
                 oldFileLocation,
                 newFileLocation,
               );
               if (context.mounted) {
                 ScaffoldMessenger.of(context).showSnackBar(
                   SnackBar(
                     backgroundColor: Colors.green,
                     content: Text("Successfully Renamed"),
                   ),
                 );
               }
             } catch (e) {
               if (context.mounted) {
                 ScaffoldMessenger.of(context).showSnackBar(
                   SnackBar(
                     backgroundColor: Colors.red,
                     content: Text("Failed to rename file"),
                   ),
                 );
               }
             }
           }
           if(context.mounted) {
             Navigator.pop(context,true);
           }
          },
          child: Text('OK'),
        ),
      ],
    );
  }
}
