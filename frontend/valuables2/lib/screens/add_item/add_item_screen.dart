// The code in this file sets up the page for users to add a lost/found item
// so it can be viewed by other users
import 'package:flutter/material.dart';
import './add_item_form.dart';

class AddItemScreen extends StatelessWidget {
  const AddItemScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('Add Item'),
      ),
      body: const SingleChildScrollView(
        padding: EdgeInsets.all(16.0),
        child: AddItemForm(),
      ),
    );
  }
}
