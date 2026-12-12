import 'dart:convert';

class Lucro {
  final int id;
  final DateTime dia;
  final String nome;
  final String? descricao;
  final double preco;
  final bool? criadoPorCobranca;

  Lucro({
    required this.id,
    required this.dia,
    required this.nome,
    required this.descricao,
    required this.preco,
    this.criadoPorCobranca,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nome': nome,
      'descricao': descricao,
      'preco': preco,
      'dia': dia.toIso8601String(),
      'criadoPorCobranca': criadoPorCobranca,
    };
  }

  factory Lucro.fromMap(Map<String, dynamic> map) {
    return Lucro(
      id: map['id'] ?? 0,
      dia: map['dia'] != null ? DateTime.parse(map['dia']) : DateTime.now(),
      nome: map['nome'] ?? '',
      descricao: map['descricao'],
      preco: map['preco'] ?? 0,
      criadoPorCobranca: map['criadoPorCobranca'],
    );
  }

  static String encode(List<Lucro> lucro) =>
      json.encode(lucro.map<Map<String, dynamic>>((p) => p.toMap()).toList());

  static List<Lucro> decode(String lucroJson) =>
      (json.decode(lucroJson) as List<dynamic>)
          .map<Lucro>((item) => Lucro.fromMap(item))
          .toList();
}
