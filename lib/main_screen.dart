import 'package:flutter/material.dart';

// Molde de cada kit escolar (1.º ao 5.º ano e extras)
class KitEscolar {
  final String id;
  final String titulo;
  final int ano;
  final String descricao;
  final String assetPath;
  final IconData fallbackIcon;
  final int disponiveis;

  const KitEscolar({
    required this.id,
    required this.titulo,
    required this.ano,
    required this.descricao,
    required this.assetPath,
    required this.fallbackIcon,
    required this.disponiveis,
  });
}

// Ecrã principal (HOME)
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  // 0 = Home, 1 = histórico (a fazer depois), 2 = perfil/definições (a fazer depois)
  int _selectedNavIndex = 0;

  // Pesquisa e filtros
  final TextEditingController _searchController = TextEditingController();
  String _termoPesquisa = '';
  int? _anoSelecionado;
  bool _apenasDisponiveis = false;

  // Lista dos kits para testar o visual, imagens e filtros
  final List<KitEscolar> _kits = const [
    KitEscolar(
      id: 'k1',
      titulo: 'Kit 1.º Ano',
      ano: 1,
      descricao: 'Estojo completo, lápis HB, borracha, cadernos pautados.',
      assetPath: 'assets/images/kit_1ano.png',
      fallbackIcon: Icons.edit_note,
      disponiveis: 18,
    ),
    KitEscolar(
      id: 'k2',
      titulo: 'Kit 2.º Ano',
      ano: 2,
      descricao: 'Lápis de cor, cola bastão, tesoura, cadernos quadriculados.',
      assetPath: 'assets/images/kit_2ano.png',
      fallbackIcon: Icons.color_lens_outlined,
      disponiveis: 12,
    ),
    KitEscolar(
      id: 'k3',
      titulo: 'Kit 3.º Ano',
      ano: 3,
      descricao: 'Cadernos A4, régua 20 cm, canetas azuis e vermelhas.',
      assetPath: 'assets/images/kit_3ano.png',
      fallbackIcon: Icons.straighten,
      disponiveis: 9,
    ),
    KitEscolar(
      id: 'k4',
      titulo: 'Kit 4.º Ano',
      ano: 4,
      descricao: 'Dossier A4, esquadro, transferidor, folhas de arquivo.',
      assetPath: 'assets/images/kit_4ano.png',
      fallbackIcon: Icons.architecture,
      disponiveis: 6,
    ),
    KitEscolar(
      id: 'k5',
      titulo: 'Kit 5.º Ano',
      ano: 5,
      descricao: 'Material de desenho técnico, calculadora básica, dossiers.',
      assetPath: 'assets/images/kit_5ano.png',
      fallbackIcon: Icons.calculate_outlined,
      disponiveis: 14,
    ),
    KitEscolar(
      id: 'k6',
      titulo: 'Pack Extras',
      ano: 1,
      descricao: 'Resmas A4, marcadores, capas de proteção e etiquetas.',
      assetPath: 'assets/images/kit_extras.png',
      fallbackIcon: Icons.inventory_2_outlined,
      disponiveis: 25,
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Filtra os kits pelo texto da pesquisa e pelos filtros escolhidos
  List<KitEscolar> get _kitsFiltrados {
    return _kits.where((kit) {
      final matchesAno = _anoSelecionado == null || kit.ano == _anoSelecionado;
      final matchesDisp = !_apenasDisponiveis || kit.disponiveis > 0;
      final query = _termoPesquisa.trim().toLowerCase();
      final matchesQuery = query.isEmpty ||
          kit.titulo.toLowerCase().contains(query) ||
          kit.descricao.toLowerCase().contains(query) ||
          '${kit.ano}º ano'.contains(query) ||
          '${kit.ano}.º ano'.contains(query);
      return matchesAno && matchesDisp && matchesQuery;
    }).toList();
  }

  // Abre a janela de filtros (1.º ao 5.º ano + stock disponível)
  void _abrirFiltros() {
    int? tempAno = _anoSelecionado;
    bool tempDisp = _apenasDisponiveis;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Filtrar Kits Escolares',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Ano de escolaridade (1.º ao 5.º)',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('Todos'),
                        selected: tempAno == null,
                        onSelected: (_) => setModalState(() => tempAno = null),
                      ),
                      for (int ano = 1; ano <= 5; ano++)
                        ChoiceChip(
                          label: Text('$ano.º Ano'),
                          selected: tempAno == ano,
                          onSelected: (_) => setModalState(() => tempAno = ano),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Apenas com stock disponível'),
                    value: tempDisp,
                    onChanged: (v) => setModalState(() => tempDisp = v),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            setState(() {
                              _anoSelecionado = null;
                              _apenasDisponiveis = false;
                            });
                            Navigator.pop(ctx);
                          },
                          child: const Text('Limpar'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            setState(() {
                              _anoSelecionado = tempAno;
                              _apenasDisponiveis = tempDisp;
                            });
                            Navigator.pop(ctx);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0047FF),
                            foregroundColor: Colors.white,
                          ),
                          child: const Text('Aplicar'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // Abre os detalhes e reserva do kit ao tocar na "postagem"
  void _abrirDetalheKit(KitEscolar kit) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '${kit.titulo} • ${kit.disponiveis} disponíveis',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                kit.descricao,
                style: const TextStyle(fontSize: 14, color: Colors.black87),
              ),
              const SizedBox(height: 18),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Reserva pedida para: ${kit.titulo}')),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0047FF),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                ),
                child: const Text('Reservar este kit'),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = _kitsFiltrados;

    return Scaffold(
      backgroundColor: const Color(0xFF6B7AFF),
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            // Barra superior azul com lupa à esquerda, campo branco e botão de filtros
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1D5BFF),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          IconButton(
                            tooltip: 'Pesquisar',
                            onPressed: () {
                              setState(() {
                                _termoPesquisa = _searchController.text;
                              });
                            },
                            icon: const Icon(
                              Icons.search,
                              color: Colors.white,
                              size: 30,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Container(
                              height: 36,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: const Color(0xFF8E8E93),
                                  width: 1.2,
                                ),
                              ),
                              child: TextField(
                                controller: _searchController,
                                onChanged: (v) =>
                                    setState(() => _termoPesquisa = v),
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  color: Colors.black87,
                                ),
                                decoration: const InputDecoration(
                                  hintText: '........................................',
                                  hintStyle: TextStyle(
                                    color: Color(0xFFB5B5BA),
                                    fontSize: 12,
                                  ),
                                  border: InputBorder.none,
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 9,
                                  ),
                                  isDense: true,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          IconButton(
                            tooltip: 'Filtros',
                            onPressed: _abrirFiltros,
                            icon: Icon(
                              Icons.tune_rounded,
                              color: _anoSelecionado != null || _apenasDisponiveis
                                  ? Colors.amberAccent
                                  : Colors.white,
                              size: 24,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_anoSelecionado != null || _apenasDisponiveis) ...[
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: [
                          if (_anoSelecionado != null)
                            Chip(
                              visualDensity: VisualDensity.compact,
                              label: Text('${_anoSelecionado!}.º Ano'),
                              onDeleted: () =>
                                  setState(() => _anoSelecionado = null),
                            ),
                          if (_apenasDisponiveis)
                            Chip(
                              visualDensity: VisualDensity.compact,
                              label: const Text('Disponíveis'),
                              onDeleted: () =>
                                  setState(() => _apenasDisponiveis = false),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),

            // Grelha de 2 colunas com imagem em cima e título tipo legenda em baixo
            if (items.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'Caso não apareça pode não existir no momento, por favor tente mais tarde.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white, fontSize: 14),
                    ),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 0.78,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final kit = items[index];
                      return _KitPostCard(
                        kit: kit,
                        onTap: () => _abrirDetalheKit(kit),
                      );
                    },
                    childCount: items.length,
                  ),
                ),
              ),
          ],
        ),
      ),

      // Barra inferior azul escura com os 3 ícones
      bottomNavigationBar: Container(
        height: 68,
        color: const Color(0xFF0020A8),
        child: SafeArea(
          top: false,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              IconButton(
                tooltip: 'Home',
                onPressed: () => setState(() => _selectedNavIndex = 0),
                icon: Icon(
                  Icons.home,
                  size: 32,
                  color: _selectedNavIndex == 0
                      ? Colors.white
                      : const Color(0xFF5B7FFF),
                ),
              ),
              IconButton(
                tooltip: 'Histórico (em breve)',
                onPressed: () {
                  setState(() => _selectedNavIndex = 1);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Página de histórico ainda por fazer.'),
                    ),
                  );
                },
                icon: Icon(
                  Icons.description_outlined,
                  size: 30,
                  color: _selectedNavIndex == 1
                      ? Colors.white
                      : const Color(0xFF5B7FFF),
                ),
              ),
              IconButton(
                tooltip: 'Perfil / Definições (em breve)',
                onPressed: () {
                  setState(() => _selectedNavIndex = 2);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Ecrã de perfil/definições ainda por fazer.'),
                    ),
                  );
                },
                icon: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _selectedNavIndex == 2
                        ? Colors.white
                        : const Color(0xFF5B7FFF),
                  ),
                  child: const Icon(
                    Icons.person,
                    size: 22,
                    color: Color(0xFF0020A8),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Cartão tipo "postagem": imagem em cima + título tipo legenda no bloco azul em baixo
class _KitPostCard extends StatelessWidget {
  final KitEscolar kit;
  final VoidCallback onTap;

  const _KitPostCard({
    required this.kit,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Parte branca superior com a imagem do kit
          Expanded(
            flex: 65,
            child: Container(
              color: Colors.white,
              padding: const EdgeInsets.all(6),
              child: Image.asset(
                kit.assetPath,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) {
                  return Container(
                    color: const Color(0xFFF5F7FC),
                    child: Icon(
                      kit.fallbackIcon,
                      size: 46,
                      color: const Color(0xFF0047FF),
                    ),
                  );
                },
              ),
            ),
          ),

          // Bloco azul inferior com o título tipo legenda de postagem
          Expanded(
            flex: 35,
            child: Container(
              color: const Color(0xFF0D5BFF),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              alignment: Alignment.centerLeft,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    kit.titulo,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${kit.ano}.º ano • ${kit.disponiveis} disp.',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}