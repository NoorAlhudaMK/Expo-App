import 'package:flutter/material.dart';

import '../../../Core/Colors/app_colors.dart';
import '../../../Data/ProductModel.dart';

class ProductDetailsView extends StatelessWidget {
  final Product product;
  final AppColors colors = AppColors();

  ProductDetailsView({required this.product});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: colors.scaffoldBackground,
      appBar: AppBar(
        iconTheme: IconThemeData(color: colors.primary),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Image.network(product.imageUrl, height: 300, width: double.infinity, fit: BoxFit.cover),
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.name, style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: colors.textMain)),
                  SizedBox(height: 10),
                  Text(product.description, style: TextStyle(fontSize: 16, color: colors.textSecondary)),
                  SizedBox(height: 30),
                  Text("أدخل الكمية أو الوزن:", style: TextStyle(fontWeight: FontWeight.bold, color: colors.primary)),
                  SizedBox(height: 10),
                  TextField(
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: colors.inputFill,
                      hintText: "مثال: 2 كجم أو 3 قطع",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: colors.inputBorder),
                      ),
                    ),
                  ),
                  SizedBox(height: 40),
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                          backgroundColor: colors.primary,
                          foregroundColor: colors.mintAccent,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))
                      ),
                      child: Text("إضافة إلى السلة", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ),
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}