import 'package:flutter/material.dart';
import '../models/pokemon.dart';
import '../services/pokemon_service.dart';
import '../widgets/pokemon_card.dart';
import '../widgets/shimmer_loading.dart';
import '../widgets/pokeball_spinner.dart';
import 'pokemon_detail_screen.dart';

class PokemonListScreen extends StatefulWidget {
  const PokemonListScreen({super.key});

  @override
  State<PokemonListScreen> createState() => _PokemonListScreenState();
}

class _PokemonListScreenState extends State<PokemonListScreen> {
  List<Pokemon> _pokemons = [];
  bool _isLoading = true;
  bool _isGridView = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadPokemon();
  }

  Future<void> _loadPokemon() async {
    try {
      final data = await PokemonService.fetchPokemonList();
      setState(() {
        _pokemons = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  void _openDetail(Pokemon pokemon) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PokemonDetailScreen(pokemon: pokemon),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pokédex'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(_isGridView ? Icons.view_list : Icons.grid_view),
            onPressed: () {
              setState(() {
                _isGridView = !_isGridView;
              });
            },
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return _isGridView
          ? GridView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: 8,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 0.78,
              ),
              itemBuilder: (context, index) => const ShimmerLoading(),
            )
          : const Center(child: PokeballSpinner());
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Error: $_errorMessage',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16),
          ),
        ),
      );
    }

    if (_pokemons.isEmpty) {
      return const Center(
        child: Text(
          'No Pokémon found',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: _isGridView ? _buildGridView() : _buildListView(),
    );
  }

  Widget _buildGridView() {
    return GridView.builder(
      key: const ValueKey('grid_view'),
      padding: const EdgeInsets.all(16),
      itemCount: _pokemons.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 0.78,
      ),
      itemBuilder: (context, index) {
        final pokemon = _pokemons[index];

        return TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: Duration(milliseconds: 350 + (index * 50)),
          curve: Curves.easeOutBack,
          builder: (context, value, child) {
            return Opacity(
              opacity: value.clamp(0, 1),
              child: Transform.translate(
                offset: Offset(0, 25 * (1 - value)),
                child: child,
              ),
            );
          },
          child: PokemonCard(
            pokemon: pokemon,
            animation: const AlwaysStoppedAnimation(1),
            onTap: () => _openDetail(pokemon),
          ),
        );
      },
    );
  }

  Widget _buildListView() {
    return ListView.builder(
      key: const ValueKey('list_view'),
      padding: const EdgeInsets.all(16),
      itemCount: _pokemons.length,
      itemBuilder: (context, index) {
        final pokemon = _pokemons[index];

        return TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: Duration(milliseconds: 250 + (index * 40)),
          curve: Curves.easeOut,
          builder: (context, value, child) {
            return Opacity(
              opacity: value.clamp(0, 1),
              child: Transform.translate(
                offset: Offset(-20 * (1 - value), 0),
                child: child,
              ),
            );
          },
          child: HoverPokemonTile(
            pokemon: pokemon,
            onTap: () => _openDetail(pokemon),
          ),
        );
      },
    );
  }
}

class HoverPokemonTile extends StatefulWidget {
  final Pokemon pokemon;
  final VoidCallback onTap;

  const HoverPokemonTile({
    super.key,
    required this.pokemon,
    required this.onTap,
  });

  @override
  State<HoverPokemonTile> createState() => _HoverPokemonTileState();
}

class _HoverPokemonTileState extends State<HoverPokemonTile> {
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    final primaryColor = widget.pokemon.types.isNotEmpty
        ? Pokemon.typeColor(widget.pokemon.types.first)
        : Colors.grey;

    final pokemonName = widget.pokemon.name.isNotEmpty
        ? widget.pokemon.name[0].toUpperCase() +
            widget.pokemon.name.substring(1)
        : 'Unknown';

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovering = true),
      onExit: (_) => setState(() => _isHovering = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        margin: EdgeInsets.only(bottom: _isHovering ? 12 : 8),
        transform: Matrix4.identity()
          ..translate(_isHovering ? 8.0 : 0.0, _isHovering ? -2.0 : 0.0)
          ..scale(_isHovering ? 1.02 : 1.0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: primaryColor.withOpacity(_isHovering ? 0.20 : 0.08),
              blurRadius: _isHovering ? 18 : 10,
              offset: Offset(0, _isHovering ? 10 : 4),
            ),
          ],
        ),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          decoration: BoxDecoration(
            color: _isHovering
                ? primaryColor.withOpacity(0.12)
                : Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: _isHovering
                  ? primaryColor.withOpacity(0.45)
                  : Colors.black12,
            ),
          ),
          child: ListTile(
            onTap: widget.onTap,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 10,
            ),
            leading: Hero(
              tag: 'pokemon-${widget.pokemon.id}',
              child: Image.network(
                widget.pokemon.imageUrl,
                width: 56,
                height: 56,
                fit: BoxFit.contain,
              ),
            ),
            title: AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOut,
              style: TextStyle(
                fontSize: _isHovering ? 17 : 16,
                fontWeight: FontWeight.bold,
                color: _isHovering ? primaryColor : Colors.black87,
              ),
              child: Text(pokemonName),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: widget.pokemon.types.map((type) {
                  final color = Pokemon.typeColor(type);
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: color.withOpacity(_isHovering ? 0.22 : 0.14),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      type.toUpperCase(),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: color,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            trailing: AnimatedRotation(
              duration: const Duration(milliseconds: 220),
              turns: _isHovering ? 0.03 : 0,
              child: Icon(
                Icons.arrow_forward_ios,
                size: _isHovering ? 20 : 18,
                color: _isHovering ? primaryColor : Colors.grey,
              ),
            ),
          ),
        ),
      ),
    );
  }
}