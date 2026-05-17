import 'dart:io';
import 'package:flutter/material.dart';
import '../models/obra.dart';

/// Card visual de uma Obra exibido na HomeScreen.
/// Mostra foto de capa (network ou placeholder), badge de status e progresso.
class ObraCard extends StatelessWidget {
  final Obra obra;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const ObraCard({
    super.key,
    required this.obra,
    required this.onTap,
    required this.onDelete,
  });

  Color _statusColor() {
    switch (obra.status) {
      case 'Concluída':
        return const Color(0xFF2E7D32);
      case 'Pausada':
        return const Color(0xFFE65100);
      default:
        return const Color(0xFF1565C0);
    }
  }

  IconData _statusIcon() {
    switch (obra.status) {
      case 'Concluída':
        return Icons.check_circle;
      case 'Pausada':
        return Icons.pause_circle;
      default:
        return Icons.construction;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _statusColor();

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 3,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Foto de capa + badges sobrepostos
            Stack(
              children: [
                SizedBox(
                  height: 160,
                  width: double.infinity,
                  child: _buildFoto(color),
                ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.3),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(_statusIcon(), size: 14, color: Colors.white),
                        const SizedBox(width: 4),
                        Text(
                          obra.status,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (!obra.ativo)
                  Positioned(
                    top: 10,
                    left: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'INATIVA',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ),
              ],
            ),

            // Conteúdo textual
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    obra.nome,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.person_outline,
                          size: 14, color: Colors.grey),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          obra.responsavel,
                          style: const TextStyle(
                              color: Colors.grey, fontSize: 13),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined,
                          size: 14, color: Colors.grey),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          '${obra.cidade} - ${obra.uf}',
                          style: const TextStyle(
                              color: Colors.grey, fontSize: 13),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Barra de progresso
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Progresso',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      Text(
                        '${(obra.progresso * 100).toInt()}%',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: color,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: obra.progresso,
                      backgroundColor: color.withValues(alpha: 0.15),
                      valueColor: AlwaysStoppedAnimation<Color>(color),
                      minHeight: 6,
                    ),
                  ),
                ],
              ),
            ),

            // Ação: excluir
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.only(right: 8, bottom: 4),
                child: TextButton.icon(
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline, size: 18),
                  label: const Text('Excluir'),
                  style: TextButton.styleFrom(foregroundColor: Colors.red),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Decide entre Image.network (URL http/https) e Image.file (caminho local).
  Widget _buildFoto(Color color) {
    final url = obra.fotoUrl;
    if (url == null || url.isEmpty) return _placeholder(color);

    final isRemote = url.startsWith('http://') || url.startsWith('https://');
    if (isRemote) {
      return Image.network(
        url,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _placeholder(color),
        loadingBuilder: (_, child, progress) =>
            progress == null ? child : _placeholder(color),
      );
    }
    return Image.file(
      File(url),
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => _placeholder(color),
    );
  }

  Widget _placeholder(Color color) {
    return Container(
      height: 160,
      color: color.withValues(alpha: 0.12),
      child: Center(
        child: Icon(
          _statusIcon(),
          size: 56,
          color: color.withValues(alpha: 0.5),
        ),
      ),
    );
  }
}
