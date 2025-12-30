import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:batalha_pokmon/nav.dart';
import 'package:batalha_pokmon/providers/game_provider.dart';
import 'package:batalha_pokmon/theme.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<GameProvider>().initialize();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<GameProvider>(
        builder: (context, gameProvider, child) {
          if (gameProvider.isLoading) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Carregando...',
                    style: context.textStyles.titleMedium,
                  ),
                ],
              ),
            );
          }

          final user = gameProvider.user;
          final collection = gameProvider.collection;

          return SafeArea(
            child: CustomScrollView(
              slivers: [
                SliverAppBar(
                  floating: true,
                  expandedHeight: 120,
                  backgroundColor: Colors.transparent,
                  flexibleSpace: FlexibleSpaceBar(
                    background: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Theme.of(context)
                                .colorScheme
                                .primary
                                .withValues(alpha: 0.3),
                            Theme.of(context)
                                .colorScheme
                                .secondary
                                .withValues(alpha: 0.2),
                          ],
                        ),
                      ),
                      padding: AppSpacing.paddingMd,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            'Olá, ${user?.username ?? "Treinador"}! 👋',
                            style: context.textStyles.headlineMedium?.bold,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            'Pronto para capturar Pokémon?',
                            style: context.textStyles.bodyMedium?.withColor(
                              Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: AppSpacing.paddingMd,
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      _StatisticsCard(
                        packs: user?.packs ?? 0,
                        totalCards: collection?.totalCards ?? 0,
                        uniqueCards: collection?.uniqueCards ?? 0,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      _MenuGrid(),
                      const SizedBox(height: AppSpacing.xl),
                    ]),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _StatisticsCard extends StatelessWidget {
  final int packs;
  final int totalCards;
  final int uniqueCards;

  const _StatisticsCard({
    required this.packs,
    required this.totalCards,
    required this.uniqueCards,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppSpacing.paddingLg,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Theme.of(context).colorScheme.primaryContainer,
            Theme.of(context).colorScheme.surfaceContainerHighest,
          ],
        ),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _StatItem(
                icon: Icons.shopping_bag,
                label: 'Pacotes',
                value: packs.toString(),
                color: Theme.of(context).colorScheme.primary,
              ),
              Container(
                height: 50,
                width: 1,
                color: Theme.of(context)
                    .colorScheme
                    .outline
                    .withValues(alpha: 0.3),
              ),
              _StatItem(
                icon: Icons.collections,
                label: 'Cartas',
                value: totalCards.toString(),
                color: Theme.of(context).colorScheme.secondary,
              ),
              Container(
                height: 50,
                width: 1,
                color: Theme.of(context)
                    .colorScheme
                    .outline
                    .withValues(alpha: 0.3),
              ),
              _StatItem(
                icon: Icons.auto_awesome,
                label: 'Únicas',
                value: uniqueCards.toString(),
                color: Theme.of(context).colorScheme.tertiary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatItem({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: color, size: 32),
        const SizedBox(height: AppSpacing.xs),
        Text(
          value,
          style: context.textStyles.headlineSmall?.bold.withColor(color),
        ),
        Text(
          label,
          style: context.textStyles.bodySmall?.withColor(
            Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _MenuGrid extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth > 600 ? 3 : 2;
        final aspectRatio = constraints.maxWidth > 600 ? 1.3 : 1.0;

        return GridView.count(
          crossAxisCount: crossAxisCount,
          crossAxisSpacing: AppSpacing.md,
          mainAxisSpacing: AppSpacing.md,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: aspectRatio,
          children: [
            _MenuCard(
              icon: Icons.store,
              title: 'Loja',
              description: 'Compre Pacotes',
              gradient: [
                Colors.pink.withValues(alpha: 0.8),
                Colors.redAccent.withValues(alpha: 0.5),
              ],
              onTap: () => context.push('/shop'),
            ),
            _MenuCard(
              icon: Icons.catching_pokemon,
              title: 'Abrir Pacotes',
              description: 'Inventário de Pacotes', // Updated description
              gradient: [
                Theme.of(context).colorScheme.primary.withValues(alpha: 0.8),
                Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
              ],
              onTap: () => context.push('/pack-opening'),
            ),
            _MenuCard(
              icon: Icons.collections_bookmark,
              title: 'Minha Coleção',
              description: 'Veja suas cartas',
              gradient: [
                Theme.of(context).colorScheme.secondary.withValues(alpha: 0.8),
                Theme.of(context).colorScheme.secondary.withValues(alpha: 0.5),
              ],
              onTap: () => context.push('/collection'),
            ),
            _MenuCard(
              icon: Icons.stars,
              title: 'Missões',
              description: 'Ganhe recompensas',
              gradient: [
                Theme.of(context).colorScheme.tertiary.withValues(alpha: 0.8),
                Theme.of(context).colorScheme.tertiary.withValues(alpha: 0.5),
              ],
              onTap: () => context.push('/missions'),
            ),
            _MenuCard(
              icon: Icons.sports_kabaddi, // OR sword icon
              title: 'Batalha',
              description: 'Lute contra Bots',
              gradient: [
                Colors.orange.withValues(alpha: 0.8),
                Colors.deepOrange.withValues(alpha: 0.5),
              ],
              onTap: () => context.push('/battle/setup'),
            ),
            _MenuCard(
              icon: Icons.science,
              title: 'Laboratório',
              description: 'Recicle e Crie',
              gradient: [
                Colors.purple.withValues(alpha: 0.8),
                Colors.deepPurple.withValues(alpha: 0.5),
              ],
              onTap: () => context.push(AppRoutes.laboratory),
            ),
          ],
        );
      },
    );
  }
}

class _MenuCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final List<Color> gradient;
  final VoidCallback onTap;

  const _MenuCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.gradient,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: gradient,
          ),
          borderRadius: BorderRadius.circular(AppRadius.lg),
          boxShadow: [
            BoxShadow(
              color: gradient[0].withValues(alpha: 0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: AppSpacing.paddingMd,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 48,
                color: Colors.white,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                title,
                style: context.textStyles.titleMedium?.bold
                    .withColor(Colors.white),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                description,
                style: context.textStyles.bodySmall?.withColor(
                  Colors.white.withValues(alpha: 0.9),
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
