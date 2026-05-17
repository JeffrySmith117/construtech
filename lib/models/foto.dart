class Foto {
  final int? id;
  final int obraId;
  final String caminho;
  final String dataCadastro;

  Foto({
    this.id,
    required this.obraId,
    required this.caminho,
    required this.dataCadastro,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'obra_id': obraId,
      'caminho': caminho,
      'data_cadastro': dataCadastro,
    };
  }

  factory Foto.fromMap(Map<String, dynamic> map) {
    return Foto(
      id: map['id'] as int?,
      obraId: map['obra_id'] as int,
      caminho: map['caminho'] as String,
      dataCadastro: map['data_cadastro'] as String? ?? '',
    );
  }
}
