import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:batalha_pokmon/providers/game_provider.dart';
import 'package:batalha_pokmon/models/pokemon_card.dart';
import 'package:batalha_pokmon/widgets/pokemon_card_widget.dart';
import 'package:batalha_pokmon/widgets/pack_widget.dart';
import 'package:batalha_pokmon/theme.dart';

class PackOpeningPage extends StatefulWidget {
  final List<PokemonCard>? openedCards;

  const PackOpeningPage({super.key, this.openedCards});

  @override
  State<PackOpeningPage> createState() => _PackOpeningPageState();
}

class _PackOpeningPageState extends State<PackOpeningPage> {
  List<PokemonCard> _revealedCards = [];
  bool _isOpening = false;
  bool _showCards = false;

  @override
  void initState() {
    super.initState();
    if (widget.openedCards != null && widget.openedCards!.isNotEmpty) {
      // Direct Result Mode
      _revealedCards = widget.openedCards!;
      // Animate entry
      WidgetsBinding.instance.addPostFrameCallback((_) {
        setState(() {
          _showCards = true;
        });
      });
    }
  }

  Future<void> _openPack() async {
    if (_isOpening) return;

    final gameProvider = context.read<GameProvider>();

    if (gameProvider.user == null || gameProvider.user!.packs <= 0) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Você não tem pacotes disponíveis!'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
      return;
    }

    setState(() {
      _isOpening = true;
      _showCards = false;
      _revealedCards = [];
    });

    await Future.delayed(const Duration(milliseconds: 500));

    final cards = await gameProvider.openPack();

    if (mounted) {
      setState(() {
        _revealedCards = cards;
        _showCards = true;
        _isOpening = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // If we passed opened cards, we are in "Result Mode" (from Shop)
    final isResultMode = widget.openedCards != null;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back,
              color: Theme.of(context).colorScheme.onSurface),
          onPressed: () => context.pop(),
        ),
        title: Text(isResultMode ? 'Pacote Aberto!' : 'Abrir Pacotes',
            style: context.textStyles.titleLarge?.bold),
        centerTitle: true,
      ),
      body: Consumer<GameProvider>(
        builder: (context, gameProvider, child) {
          final packsAvailable = gameProvider.user?.packs ?? 0;

          return SafeArea(
            child: SingleChildScrollView(
              padding: AppSpacing.paddingLg,
              child: Column(
                children: [
                  if (!isResultMode)
                    Container(
                      padding: AppSpacing.paddingMd,
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.shopping_bag,
                            color: Theme.of(context).colorScheme.primary,
                            size: 28,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Text(
                            'Pacotes Disponíveis: $packsAvailable',
                            style:
                                context.textStyles.titleMedium?.bold.withColor(
                              Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: AppSpacing.xxl),
                  if (!_showCards && !isResultMode) ...[
                    Center(
                      child: Column(
                        children: [
                          _isOpening
                              ? PackWidget(disabled: true)
                                  .animate(
                                      onPlay: (controller) =>
                                          controller.repeat())
                                  .shimmer(duration: 1200.ms)
                                  .shake(duration: 1200.ms, hz: 2)
                              : PackWidget(
                                  onTap: _openPack,
                                  disabled: packsAvailable <= 0,
                                ),
                          const SizedBox(height: AppSpacing.xl),
                          if (_isOpening)
                            Column(
                              children: [
                                CircularProgressIndicator(
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                                const SizedBox(height: AppSpacing.md),
                                Text(
                                  'Abrindo pacote...',
                                  style:
                                      context.textStyles.titleMedium?.withColor(
                                    Theme.of(context).colorScheme.primary,
                                  ),
                                ).animate().fadeIn(duration: 600.ms),
                              ],
                            )
                          else if (packsAvailable > 0)
                            ElevatedButton.icon(
                              onPressed: _openPack,
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    Theme.of(context).colorScheme.primary,
                                foregroundColor:
                                    Theme.of(context).colorScheme.onPrimary,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.xl,
                                  vertical: AppSpacing.md,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.lg),
                                ),
                              ),
                              icon:
                                  const Icon(Icons.catching_pokemon, size: 24),
                              label: Text(
                                'ABRIR PACOTE',
                                style: context.textStyles.titleMedium?.bold,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                  if (_showCards && _revealedCards.isNotEmpty) ...[
                    Text(
                      'Suas Novas Cartas! 🎉',
                      style: context.textStyles.headlineMedium?.bold,
                      textAlign: TextAlign.center,
                    )
                        .animate()
                        .fadeIn(duration: 600.ms)
                        .slideY(begin: -0.3, end: 0),
                    const SizedBox(height: AppSpacing.lg),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final isWide = constraints.maxWidth > 600;
                        final crossAxisCount = isWide ? 3 : 2;

                        return GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: crossAxisCount,
                            crossAxisSpacing: AppSpacing.md,
                            mainAxisSpacing: AppSpacing.md,
                            childAspectRatio: 0.7,
                          ),
                          itemCount: _revealedCards.length,
                          itemBuilder: (context, index) {
                            final card = _revealedCards[index];
                            return PokemonCardWidget(
                              card: card,
                              showStats: true,
                              onTap: () =>
                                  context.push('/card-detail', extra: card),
                            )
                                .animate()
                                .fadeIn(
                                  duration: 600.ms,
                                  delay: (index * 200).ms,
                                )
                                .scale(
                                  begin: const Offset(0.5, 0.5),
                                  end: const Offset(1, 1),
                                  duration: 600.ms,
                                  delay: (index * 200).ms,
                                )
                                .shimmer(
                                  duration: 1200.ms,
                                  delay: (index * 200).ms,
                                );
                          },
                        );
                      },
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        OutlinedButton.icon(
                          onPressed: () => context.pop(),
                          style: OutlinedButton.styleFrom(
                            foregroundColor:
                                Theme.of(context).colorScheme.primary,
                            side: BorderSide(
                              color: Theme.of(context).colorScheme.primary,
                              width: 2,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.lg,
                              vertical: AppSpacing.md,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(AppRadius.md),
                            ),
                          ),
                          icon: Icon(
                              isResultMode ? Icons.arrow_back : Icons.home),
                          label: Text(isResultMode ? 'Voltar' : 'Início'),
                        ),
                        if (!isResultMode && packsAvailable > 0) ...[
                          const SizedBox(width: AppSpacing.md),
                          ElevatedButton.icon(
                            onPressed: () {
                              setState(() {
                                _showCards = false;
                                _revealedCards = [];
                              });
                              _openPack();
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  Theme.of(context).colorScheme.primary,
                              foregroundColor:
                                  Theme.of(context).colorScheme.onPrimary,
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.lg,
                                vertical: AppSpacing.md,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(AppRadius.md),
                              ),
                            ),
                            icon: const Icon(Icons.refresh),
                            label: const Text('Abrir Outro'),
                          ),
                        ],
                      ],
                    ),
                  ],
                  const SizedBox(height: AppSpacing.xl),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
