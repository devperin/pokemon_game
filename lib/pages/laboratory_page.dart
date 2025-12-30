import 'package:flutter/material.dart';
import 'package:batalha_pokmon/pages/recycling_page.dart';
import 'package:batalha_pokmon/pages/crafting_page.dart';

class LaboratoryPage extends StatelessWidget {
  const LaboratoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Laboratório'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.recycling), text: 'Reciclagem'),
              Tab(icon: Icon(Icons.science), text: 'Criação'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            RecyclingPage(),
            CraftingPage(),
          ],
        ),
      ),
    );
  }
}
