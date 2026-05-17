import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import '../models/foto.dart';
import '../models/obra.dart';
import '../models/trabalhador.dart';
import '../providers/obra_provider.dart';
import '../services/database_service.dart';
import '../widgets/trabalhador_card.dart';

/// Tela de detalhe de uma obra, com listagem e gerenciamento de trabalhadores.
///
/// Fluxo: Home → ObraDetail → CadastroTrabalhador
/// Recebe o objeto [Obra] como argumento de navegação.
class ObraDetailScreen extends StatefulWidget {
  final Obra obra;

  const ObraDetailScreen({super.key, required this.obra});

  @override
  State<ObraDetailScreen> createState() => _ObraDetailScreenState();
}

class _ObraDetailScreenState extends State<ObraDetailScreen> {
  final DatabaseService _db = DatabaseService();

  List<Trabalhador> _trabalhadores = [];
  List<Foto> _fotos = [];
  bool _isLoading = true;
  String? _errorMessage;

  // Armazena a obra atual (pode ser atualizada após edição)
  late Obra _obra;

  @override
  void initState() {
    super.initState();
    _obra = widget.obra;
    _carregarTrabalhadores();
    _carregarFotos();
  }

  Future<void> _carregarFotos() async {
    try {
      final lista = await _db.getFotos(_obra.id!);
      if (!mounted) return;
      setState(() => _fotos = lista);
    } catch (_) {
      // silencioso — a seção de fotos exibirá o estado vazio
    }
  }

  Future<void> _adicionarFoto(ImageSource source) async {
    final isDesktopUnsupported = !kIsWeb &&
        source == ImageSource.camera &&
        (Platform.isLinux || Platform.isWindows);
    if (isDesktopUnsupported) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'Câmera não disponível nesta plataforma. Use a galeria/arquivo.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: source,
        maxWidth: 1600,
        imageQuality: 85,
      );
      if (picked == null) return;

      final docsDir = await getApplicationDocumentsDirectory();
      final fotosDir = Directory(p.join(docsDir.path, 'obras_fotos'));
      if (!await fotosDir.exists()) await fotosDir.create(recursive: true);

      final ext = p.extension(picked.path).isNotEmpty
          ? p.extension(picked.path)
          : '.jpg';
      final destino = p.join(
        fotosDir.path,
        'obra_${_obra.id}_${DateTime.now().millisecondsSinceEpoch}$ext',
      );
      await File(picked.path).copy(destino);

      final agora = DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now());
      await _db.insertFoto(Foto(
        obraId: _obra.id!,
        caminho: destino,
        dataCadastro: agora,
      ));
      await _carregarFotos();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Foto adicionada à obra.'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro ao adicionar foto: $e'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _confirmarRemocaoFoto(Foto foto) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remover Foto'),
        content: const Text('Deseja remover esta foto da obra?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Remover',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (confirmar != true) return;

    await _db.deleteFoto(foto.id!);
    // Tenta remover o arquivo do disco
    try {
      final f = File(foto.caminho);
      if (await f.exists()) await f.delete();
    } catch (_) {}
    await _carregarFotos();
  }

  void _verFotoEmTelaCheia(Foto foto) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => _FullscreenFotoView(foto: foto),
      ),
    );
  }

  void _mostrarBottomSheetFoto() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined,
                  color: Color(0xFF1E3A5F)),
              title: const Text('Tirar foto com a câmera'),
              onTap: () {
                Navigator.pop(ctx);
                _adicionarFoto(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined,
                  color: Color(0xFF1E3A5F)),
              title: const Text('Escolher da galeria'),
              onTap: () {
                Navigator.pop(ctx);
                _adicionarFoto(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  /// Carrega a lista de trabalhadores da obra atual do SQLite.
  Future<void> _carregarTrabalhadores() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final lista = await _db.getTrabalhadores(_obra.id!);
      setState(() {
        _trabalhadores = lista;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Erro ao carregar trabalhadores: ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  /// Navega para edição da obra e recarrega se houve mudanças.
  Future<void> _editarObra() async {
    await Navigator.pushNamed(
      context,
      '/cadastro-obra',
      arguments: _obra,
    );

    // Recarrega a obra atualizada do banco após edição
    if (!mounted) return;
    final obraAtualizada = await _db.getObraById(_obra.id!);
    if (!mounted) return;
    if (obraAtualizada != null) {
      setState(() => _obra = obraAtualizada);
      context.read<ObraProvider>().loadObras();
    }
  }

  /// Exibe diálogo de confirmação e remove um trabalhador.
  Future<void> _confirmarRemocaoTrabalhador(Trabalhador t) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remover Trabalhador'),
        content: Text('Deseja remover ${t.nome} desta obra?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Remover',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmar == true) {
      await _db.deleteTrabalhador(t.id!);
      await _carregarTrabalhadores();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${t.nome} removido da obra.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  /// Navega para edição de um trabalhador.
  Future<void> _editarTrabalhador(Trabalhador t) async {
    await Navigator.pushNamed(
      context,
      '/cadastro-trabalhador',
      arguments: {'obraId': _obra.id!, 'trabalhador': t},
    );
    await _carregarTrabalhadores();
  }

  /// Retorna a cor correspondente ao status da obra.
  Color _statusColor(String status) {
    switch (status) {
      case 'Em andamento':
        return Colors.blue;
      case 'Concluída':
        return Colors.green;
      case 'Pausada':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColor(_obra.status);

    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F8),
      appBar: AppBar(
        title: Text(
          _obra.nome,
          style: const TextStyle(
              color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
          overflow: TextOverflow.ellipsis,
        ),
        backgroundColor: const Color(0xFF1E3A5F),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
        actions: [
          // Botão editar obra
          IconButton(
            icon: const Icon(Icons.edit_outlined, color: Colors.white),
            onPressed: _editarObra,
            tooltip: 'Editar obra',
          ),
        ],
      ),
      body: Column(
        children: [
          // Card de informações da obra
          Container(
            color: const Color(0xFF1E3A5F),
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
            child: Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Status badge
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                                color: statusColor.withValues(alpha: 0.5)),
                          ),
                          child: Text(
                            _obra.status,
                            style: TextStyle(
                              color: statusColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        if (!_obra.ativo)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade200,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              'INATIVA',
                              style:
                                  TextStyle(fontSize: 11, color: Colors.grey),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Informações da obra
                    _infoRow(Icons.person_outlined, 'Responsável',
                        _obra.responsavel),
                    const SizedBox(height: 6),
                    _infoRow(Icons.location_on_outlined, 'Endereço',
                        '${_obra.endereco}, ${_obra.bairro}'),
                    const SizedBox(height: 6),
                    _infoRow(Icons.location_city_outlined, 'Cidade',
                        '${_obra.cidade} - ${_obra.uf} | CEP: ${_obra.cep}'),
                    const SizedBox(height: 6),
                    _infoRow(Icons.calendar_today_outlined, 'Início',
                        _obra.dataInicio),
                    const SizedBox(height: 12),

                    // Barra de progresso
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Progresso',
                            style: TextStyle(
                                fontWeight: FontWeight.w500, fontSize: 13)),
                        Text(
                          '${(_obra.progresso * 100).toInt()}%',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: statusColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    LinearProgressIndicator(
                      value: _obra.progresso,
                      backgroundColor: Colors.grey.shade200,
                      valueColor:
                          AlwaysStoppedAnimation<Color>(statusColor),
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Seção de fotos da obra
          _buildFotosSection(),

          // Seção de trabalhadores
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                const Icon(Icons.people_outline,
                    color: Color(0xFF1E3A5F), size: 20),
                const SizedBox(width: 6),
                const Text(
                  'Trabalhadores',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Color(0xFF1E3A5F),
                  ),
                ),
                const Spacer(),
                // Contador de trabalhadores
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E3A5F).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${_trabalhadores.length}',
                    style: const TextStyle(
                      color: Color(0xFF1E3A5F),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Lista de trabalhadores
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _errorMessage != null
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.error_outline,
                                color: Colors.red, size: 48),
                            const SizedBox(height: 12),
                            Text(_errorMessage!,
                                textAlign: TextAlign.center),
                            const SizedBox(height: 12),
                            ElevatedButton(
                              onPressed: _carregarTrabalhadores,
                              child: const Text('Tentar novamente'),
                            ),
                          ],
                        ),
                      )
                    : _trabalhadores.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.person_add_outlined,
                                    size: 64,
                                    color: Colors.grey.shade300),
                                const SizedBox(height: 12),
                                Text(
                                  'Nenhum trabalhador cadastrado.\nToque em + para adicionar.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                      color: Colors.grey.shade500),
                                ),
                              ],
                            ),
                          )
                        : RefreshIndicator(
                            onRefresh: _carregarTrabalhadores,
                            color: const Color(0xFF1E3A5F),
                            child: ListView.builder(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 4),
                              itemCount: _trabalhadores.length,
                              itemBuilder: (context, index) {
                                final t = _trabalhadores[index];
                                return TrabalhadorCard(
                                  trabalhador: t,
                                  onEdit: () => _editarTrabalhador(t),
                                  onDelete: () =>
                                      _confirmarRemocaoTrabalhador(t),
                                );
                              },
                            ),
                          ),
          ),
        ],
      ),

      // FAB para adicionar trabalhador
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.pushNamed(
            context,
            '/cadastro-trabalhador',
            arguments: {'obraId': _obra.id!, 'trabalhador': null},
          );
          await _carregarTrabalhadores();
        },
        backgroundColor: const Color(0xFF1E3A5F),
        icon: const Icon(Icons.person_add, color: Colors.white),
        label: const Text('Trabalhador',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  /// Seção horizontal de fotos da obra com botão para adicionar.
  Widget _buildFotosSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.photo_library_outlined,
                  color: Color(0xFF1E3A5F), size: 20),
              const SizedBox(width: 6),
              const Text(
                'Fotos da obra',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: Color(0xFF1E3A5F),
                ),
              ),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E3A5F).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${_fotos.length}',
                  style: const TextStyle(
                    color: Color(0xFF1E3A5F),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              IconButton(
                onPressed: _mostrarBottomSheetFoto,
                icon: const Icon(Icons.add_a_photo_outlined),
                color: const Color(0xFF1E3A5F),
                tooltip: 'Adicionar foto',
              ),
            ],
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 110,
            child: _fotos.isEmpty
                ? Container(
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_photo_alternate_outlined,
                              size: 32, color: Colors.grey.shade400),
                          const SizedBox(height: 4),
                          Text(
                            'Nenhuma foto registrada. Toque em + para adicionar.',
                            style: TextStyle(
                                color: Colors.grey.shade500, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _fotos.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final foto = _fotos[index];
                      return GestureDetector(
                        onTap: () => _verFotoEmTelaCheia(foto),
                        onLongPress: () => _confirmarRemocaoFoto(foto),
                        child: Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Image.file(
                                File(foto.caminho),
                                width: 110,
                                height: 110,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Container(
                                  width: 110,
                                  height: 110,
                                  color: Colors.grey.shade200,
                                  child: Icon(Icons.broken_image_outlined,
                                      color: Colors.grey.shade500),
                                ),
                              ),
                            ),
                            Positioned(
                              top: 4,
                              right: 4,
                              child: GestureDetector(
                                onTap: () => _confirmarRemocaoFoto(foto),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.black54,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  padding: const EdgeInsets.all(4),
                                  child: const Icon(Icons.close,
                                      color: Colors.white, size: 14),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  /// Constrói uma linha de informação com ícone, label e valor.
  Widget _infoRow(IconData icon, String label, String valor) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 14, color: Colors.grey),
        const SizedBox(width: 6),
        Text(
          '$label: ',
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
        Expanded(
          child: Text(
            valor,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

/// Visualização em tela cheia de uma foto da obra.
class _FullscreenFotoView extends StatelessWidget {
  final Foto foto;
  const _FullscreenFotoView({required this.foto});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          foto.dataCadastro,
          style: const TextStyle(color: Colors.white, fontSize: 14),
        ),
      ),
      body: Center(
        child: InteractiveViewer(
          maxScale: 4,
          child: Image.file(
            File(foto.caminho),
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const Icon(
              Icons.broken_image_outlined,
              color: Colors.white54,
              size: 80,
            ),
          ),
        ),
      ),
    );
  }
}
