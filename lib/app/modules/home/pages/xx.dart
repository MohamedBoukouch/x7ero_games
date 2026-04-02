import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();

    // 👉 Auto focus when page opens
    Future.delayed(Duration(milliseconds: 300), () {
      FocusScope.of(context).requestFocus(FocusNode());
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0F),

      appBar: AppBar(
        backgroundColor: const Color(0xFF0A0A0F),
        elevation: 0,

        // 👉 BACK BUTTON
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),

        // 👉 SEARCH FIELD (LIKE IMAGE)
        title: Container(
          height: 45,
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A2E),
            borderRadius: BorderRadius.circular(30),
          ),
          child: TextField(
            controller: searchController,
            autofocus: true,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              hintText: "Search games and categories",
              hintStyle: TextStyle(color: Colors.white54),
              border: InputBorder.none,
              prefixIcon: Icon(Icons.search, color: Colors.white54),
            ),
          ),
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),

            // 👉 CATEGORY TITLE
            const Text(
              "Categories",
              style: TextStyle(color: Colors.white, fontSize: 18),
            ),

            const SizedBox(height: 10),

            // 👉 CATEGORY GRID (LIKE YOUR IMAGE)
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                childAspectRatio: 2.5,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                children: [
                  _categoryItem("Action"),
                  _categoryItem("Racing"),
                  _categoryItem("Adventure"),
                  _categoryItem("Puzzle"),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _categoryItem(String title) {
    return GestureDetector(
      onTap: () {
        print("Clicked $title");
        // 👉 filter games by category
      },
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A2E),
          borderRadius: BorderRadius.circular(12),
        ),
        alignment: Alignment.center,
        child: Text(title, style: const TextStyle(color: Colors.white)),
      ),
    );
  }
}
