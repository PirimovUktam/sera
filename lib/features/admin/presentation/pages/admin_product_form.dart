import 'package:flutter/material.dart';

class AdminProductForm extends StatelessWidget {
  const AdminProductForm({super.key, this.productId});

  final String? productId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Text(productId == null ? 'New product' : 'Edit $productId'),
      ),
    );
  }
}
