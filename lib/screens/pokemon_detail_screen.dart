import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import '../models/pokemon.dart';
import '../widgets/pokemon_stats.dart';

class PokemonDetailScreen extends StatefulWidget {
  final Pokemon pokemon;

  const PokemonDetailScreen({super.key, required this.pokemon});

  @override
  State<PokemonDetailScreen> createState() => _PokemonDetailScreenState();
}

class _PokemonDetailScreenState extends State<PokemonDetailScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  late AnimationController _floatController;
  late AnimationController _rotateController;
  late AnimationController _dragXController;
  late AnimationController _dragYController;

  bool _isPlaying = true;

  Pokemon get pokemon => widget.pokemon;

  @override
  void initState() {
    super.initState();

    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 700),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeIn),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.2),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeOut),
    );

    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);

    _rotateController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..repeat();

    _dragXController = AnimationController.unbounded(vsync: this)
      ..addListener(() => setState(() {}));

    _dragYController = AnimationController.unbounded(vsync: this)
      ..addListener(() => setState(() {}));

    _fadeController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _floatController.dispose();
    _rotateController.dispose();
    _dragXController.dispose();
    _dragYController.dispose();
    super.dispose();
  }

  void _playAnimations() {
    _floatController.repeat(reverse: true);
    _rotateController.repeat();
    setState(() {
      _isPlaying = true;
    });
  }

  void _pauseAnimations() {
    _floatController.stop();
    _rotateController.stop();
    setState(() {
      _isPlaying = false;
    });
  }

  void _stopAnimations() {
    _floatController.stop();
    _rotateController.stop();

    _dragXController.animateTo(
      0,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
    _dragYController.animateTo(
      0,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );

    _floatController.reset();
    _rotateController.reset();

    setState(() {
      _isPlaying = false;
    });
  }

  void _animateBackWithSpring({
    required double velocityX,
    required double velocityY,
  }) {
    const spring = SpringDescription(
      mass: 1,
      stiffness: 140,
      damping: 12,
    );

    _dragXController.animateWith(
      SpringSimulation(
        spring,
        _dragXController.value,
        0,
        velocityX / 1000,
      ),
    );

    _dragYController.animateWith(
      SpringSimulation(
        spring,
        _dragYController.value,
        0,
        velocityY / 1000,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final primaryType =
        pokemon.types.isNotEmpty ? pokemon.types.first : 'normal';
    final headerColor = Pokemon.typeColor(primaryType);
    final displayName = pokemon.name.isNotEmpty
        ? pokemon.name[0].toUpperCase() + pokemon.name.substring(1)
        : 'Unknown';

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: Text(displayName),
        backgroundColor: headerColor,
        foregroundColor: Colors.white,
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        headerColor.withOpacity(0.95),
                        headerColor.withOpacity(0.70),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [
                      BoxShadow(
                        color: headerColor.withOpacity(0.25),
                        blurRadius: 24,
                        offset: const Offset(0, 12),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Text(
                        '#${pokemon.id.toString().padLeft(3, '0')}',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        displayName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        alignment: WrapAlignment.center,
                        children: pokemon.types.map((type) {
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.18),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              type.toUpperCase(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 24),

                      GestureDetector(
                        onPanUpdate: (details) {
                          _dragXController.stop();
                          _dragYController.stop();

                          _dragXController.value += details.delta.dx;
                          _dragYController.value += details.delta.dy;
                        },
                        onPanEnd: (details) {
                          _animateBackWithSpring(
                            velocityX: details.velocity.pixelsPerSecond.dx,
                            velocityY: details.velocity.pixelsPerSecond.dy,
                          );
                        },
                        child: AnimatedBuilder(
                          animation: Listenable.merge([
                            _floatController,
                            _rotateController,
                            _dragXController,
                            _dragYController,
                          ]),
                          builder: (context, child) {
                            final floatOffset =
                                -18 * math.sin(_floatController.value * math.pi);
                            final yRotation =
                                _rotateController.value * 2 * math.pi;

                            return Transform(
                              alignment: Alignment.center,
                              transform: Matrix4.identity()
                                ..setEntry(3, 2, 0.0012)
                                ..translate(
                                  _dragXController.value,
                                  _dragYController.value + floatOffset,
                                )
                                ..rotateY(yRotation),
                              child: child,
                            );
                          },
                          child: Hero(
                            tag: 'pokemon-${pokemon.id}',
                            child: Image.network(
                              pokemon.imageUrl,
                              width: 220,
                              height: 220,
                              fit: BoxFit.contain,
                              errorBuilder: (context, error, stackTrace) {
                                return const Icon(
                                  Icons.catching_pokemon,
                                  size: 120,
                                  color: Colors.white,
                                );
                              },
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        alignment: WrapAlignment.center,
                        children: [
                          ElevatedButton.icon(
                            onPressed: _playAnimations,
                            icon: const Icon(Icons.play_arrow),
                            label: const Text('Play'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: headerColor,
                            ),
                          ),
                          ElevatedButton.icon(
                            onPressed: _pauseAnimations,
                            icon: const Icon(Icons.pause),
                            label: const Text('Pause'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: headerColor,
                            ),
                          ),
                          ElevatedButton.icon(
                            onPressed: _stopAnimations,
                            icon: const Icon(Icons.stop),
                            label: const Text('Stop'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: headerColor,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      Text(
                        _isPlaying
                            ? 'Animation status: PLAYING'
                            : 'Animation status: PAUSED / STOPPED',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Information',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: _InfoCard(
                              label: 'Height',
                              value: '${pokemon.height} m',
                              color: headerColor,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _InfoCard(
                              label: 'Weight',
                              value: '${pokemon.weight} kg',
                              color: headerColor,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      PokemonStats(pokemon: pokemon),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _InfoCard({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withOpacity(0.18)),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}