import 'dart:io';

import 'package:file_explorer/home/delete_confirm_dialog.dart';
import 'package:file_explorer/home/text_edit_screen.dart';
import 'package:flutter/material.dart';

import '../file_services/file_services.dart';
import 'create_or_rename_file_dialog.dart';
import 'create_or_rename_folder_dialog.dart';

class HomeScreen extends StatefulWidget {
  final Function(ThemeMode) onChangeTheme;

  const HomeScreen({super.key, required this.onChangeTheme});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FileServices _fileServices = FileServices();
  List<Directory> _currentFolderList = [];
  List<File> _currentFileList = [];
  String _currentLocation = "";

  @override
  void initState() {
    super.initState();
    _loadFileAndFolder(_currentLocation);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("File Explorer"),
        actions: [
          IconButton(
            tooltip: 'Creat new Folder',
            onPressed: () async {
              _createNewFolder("");
            },
            icon: Icon(Icons.create_new_folder),
          ),
          IconButton(
            tooltip: 'Create new File',
            onPressed: () async {
              _createNewFile("");
            },
            icon: Icon(Icons.note_add_outlined),
          ),
          PopupMenuButton<ThemeMode>(
            onSelected: (ThemeMode mode) {
              widget.onChangeTheme(mode);
            },
            itemBuilder: (cotext) {
              return [
                PopupMenuItem(value: ThemeMode.light, child: Text("Light")),
                PopupMenuItem(value: ThemeMode.dark, child: Text("Dark")),
                PopupMenuItem(value: ThemeMode.system, child: Text("System")),
              ];
            },
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: ListTile(
              leading: _currentLocation.isEmpty
                  ? null
                  : IconButton(
                onPressed: () {
                  List<String> directoryList = _currentLocation.split(
                    "/",
                  );
                  directoryList.removeLast();
                  _currentLocation = directoryList.join("/");
                  _loadFileAndFolder(_currentLocation);
                },
                icon: Icon(Icons.arrow_back_ios),
              ),
              title: _backPath(_currentLocation),
            ),
          ),
          SliverList.builder(
            itemCount: _currentFolderList.length,
            itemBuilder: (context, index) {
              Directory directory = _currentFolderList[index];
              String folderName = directory.path.split("/").last;
              String folderLocation = "$_currentLocation/$folderName";
              return ListTile(
                onTap: () {
                  _currentLocation = folderLocation;
                  _loadFileAndFolder(folderLocation);
                },
                leading: Icon(Icons.folder),
                title: Text(directory.path.split('/').last),
                subtitle: Text(directory.statSync().changed.toString()),
                trailing: PopupMenuButton<String>(
                  onSelected: (String str) async {
                    if (str == 'delete') {
                      bool isDelete = await showDialog(
                        context: context,
                        builder: (context) {
                          return DeleteConfirmDialog(
                            title: "Delete Folder",
                            content: "Are you sure to delete $folderName",
                          );
                        },
                      );
                      if (isDelete && context.mounted) {
                        _deleteFolder(
                          folderLocation: folderLocation,
                          folderName: folderName,
                          context: context,
                        );
                      }
                    } else if (str == 'rename') {
                      _renameFolder("", folderName);
                    }
                  },
                  itemBuilder: (context) {
                    return [
                      PopupMenuItem<String>(
                        value: "rename",
                        child: Text("Rename"),
                      ),
                      PopupMenuItem<String>(
                        value: "delete",
                        child: Text("Delete"),
                      ),
                    ];
                  },
                ),
              );
            },
          ),
          SliverList.builder(
            itemCount: _currentFileList.length,
            itemBuilder: (context, index) {
              File file = _currentFileList[index];
              String fileName = file.path.split("/").last;
              return ListTile(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) {
                        return TextEditScreen(
                          currentFileLocation: '$_currentLocation/$fileName',
                        );
                      },
                    ),
                  );
                },
                leading: Icon(Icons.file_copy_outlined),
                title: Text(fileName),
                subtitle: Text(file.statSync().changed.toString()),
                trailing: PopupMenuButton<String>(
                  onSelected: (String str) async {
                    if (str == 'delete') {
                      bool isDelete = await showDialog(
                        context: context,
                        builder: (context) {
                          return DeleteConfirmDialog(
                            title: "Delete File",
                            content: "Are you sure to delete $fileName",
                          );
                        },
                      );
                      if (isDelete && context.mounted) {
                        _deleteFile(
                          fileLocation: '$_currentLocation/$fileName',
                          fileName: fileName,
                          context: context,
                        );
                      }
                    } else if(str == "rename"){
                      _renameFile(fileName);
                    }
                  },
                  itemBuilder: (context) {
                    return [
                      PopupMenuItem<String>(
                        value: "rename",
                        child: Text("Rename"),
                      ),
                      PopupMenuItem<String>(
                        value: "delete",
                        child: Text("Delete"),
                      ),
                    ];
                  },
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _backPath(String path) {
    final splitPath = path.split("/").where((e) => e.isNotEmpty).toList();
    if (splitPath.isEmpty) {
      return Text("/");
    }

    List<String> currentPath = [];
    return Wrap(
      children: List.generate(splitPath.length, (index) {
        currentPath = splitPath.sublist(0, index + 1);
        final fullPath = "/${currentPath.join("/")}";
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            GestureDetector(
              onTap: () {
                setState(() {
                  _currentLocation = fullPath;
                });
                _loadFileAndFolder(fullPath);
              },
              child: Text(splitPath[index]),
            ),
            if (index != splitPath.length - 1) Text("/"),
          ],
        );
      }),
    );
  }

  void _loadFileAndFolder(String path) async {
    _currentFolderList = await _fileServices.getFolderList(path);
    _currentFileList = await _fileServices.getFileList(path);
    setState(() {});
  }

  void _createNewFolder(String path) async {
    bool isOK = await showDialog(
      context: context,
      builder: (context) {
        return CreateOrRenameFolderDialog(
          currentLocation: "$_currentLocation/",
        );
      },
    );
    if (isOK) {
      _loadFileAndFolder(_currentLocation);
    }
  }

  void _renameFolder(String path, String oldName) async {
    bool isOK = await showDialog(
      context: context,
      builder: (context) {
        return CreateOrRenameFolderDialog(
          currentLocation: "$_currentLocation/",
          oldName: oldName,
        );
      },
    );
    if (isOK) {
      _loadFileAndFolder(_currentLocation);
    }
  }

  void _createNewFile(String path) async {
    bool isOK = await showDialog(
      context: context,
      builder: (context) {
        return CreateOrRenameFileDialog(currentLocation: '$_currentLocation/');
      },
    );
    if (isOK) {
      _loadFileAndFolder(_currentLocation);
    }
  }
  void _renameFile(String oldFileName) async {
    bool isOk = await showDialog(
      context: context,
      builder: (context) {
        return CreateOrRenameFileDialog(
          currentLocation: "$_currentLocation/",
          oldFileName: oldFileName,
        );
      },
    );
    if (isOk) {
      _loadFileAndFolder(_currentLocation);
    }
  }

  void _deleteFolder({
    required String folderLocation,
    required String folderName,
    required BuildContext context,
  }) async {
    try {
      await _fileServices.deleteFolder(folderLocation);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.green,
            content: Text("Delete success $folderName"),
          ),
        );
      }
      _loadFileAndFolder(_currentLocation);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.red,
            content: Text("Delete Failed $folderName"),
          ),
        );
      }
    }
  }

  void _deleteFile({
    required String fileLocation,
    required String fileName,
    required BuildContext context,
  }) async {
    try {
      await _fileServices.deleteFile(fileLocation);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.green,
            content: Text("Delete success $fileName"),
          ),
        );
      }
      _loadFileAndFolder(_currentLocation);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.red,
            content: Text("Delete Failed $fileName"),
          ),
        );
      }
    }
  }
}
