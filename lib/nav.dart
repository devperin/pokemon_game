import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:batalha_pokmon/pages/home_page.dart';
import 'package:batalha_pokmon/pages/pack_opening_page.dart';
import 'package:batalha_pokmon/pages/collection_page.dart';
import 'package:batalha_pokmon/pages/missions_page.dart';
import 'package:batalha_pokmon/pages/card_detail_page.dart';
import 'package:batalha_pokmon/models/pokemon_card.dart';
import 'package:batalha_pokmon/pages/battle_setup_page.dart';
import 'package:batalha_pokmon/pages/battle_page.dart';
import 'package:batalha_pokmon/pages/laboratory_page.dart';
import 'package:batalha_pokmon/pages/shop_page.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: AppRoutes.home,
    routes: [
      GoRoute(
        path: AppRoutes.home,
        name: 'home',
        pageBuilder: (context, state) => NoTransitionPage(
          child: const HomePage(),
        ),
      ),
      GoRoute(
        path: AppRoutes.shop,
        name: 'shop',
        pageBuilder: (context, state) => const MaterialPage(
          child: ShopPage(),
        ),
      ),
      GoRoute(
        path: AppRoutes.packOpening,
        name: 'pack-opening',
        pageBuilder: (context, state) {
          final openedCards = state.extra as List<PokemonCard>?;
          return MaterialPage(
            child: PackOpeningPage(openedCards: openedCards),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.collection,
        name: 'collection',
        pageBuilder: (context, state) => MaterialPage(
          child: const CollectionPage(),
        ),
      ),
      GoRoute(
        path: AppRoutes.missions,
        name: 'missions',
        pageBuilder: (context, state) => MaterialPage(
          child: const MissionsPage(),
        ),
      ),
      GoRoute(
        path: AppRoutes.cardDetail,
        name: 'card-detail',
        pageBuilder: (context, state) {
          final card = state.extra as PokemonCard;
          return MaterialPage(
            child: CardDetailPage(card: card),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.battleSetup,
        name: 'battle-setup',
        pageBuilder: (context, state) => const MaterialPage(
          child: BattleSetupPage(),
        ),
      ),
      GoRoute(
        path: AppRoutes.battleActive,
        name: 'battle-active',
        pageBuilder: (context, state) => const MaterialPage(
          child: BattlePage(),
        ),
      ),
      GoRoute(
        path: AppRoutes.laboratory,
        name: 'laboratory',
        pageBuilder: (context, state) => const MaterialPage(
          child: LaboratoryPage(),
        ),
      ),
    ],
  );
}

class AppRoutes {
  static const String home = '/';
  static const String shop = '/shop';
  static const String packOpening = '/pack-opening';
  static const String collection = '/collection';
  static const String missions = '/missions';
  static const String cardDetail = '/card-detail';
  static const String battleSetup = '/battle/setup';
  static const String battleActive = '/battle/active';
  static const String laboratory = '/laboratory';
}
