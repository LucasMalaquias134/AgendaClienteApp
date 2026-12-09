import 'dart:convert';

class Prejuizo {
  final int id;
  final DateTime dia;
  final String nome;
  final String? descricao;
  final double preco;

  Prejuizo({
    required this.id,
    required this.dia,
    required this.nome,
    required this.descricao,
    required this.preco,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nome': nome,
      'descricao': descricao,
      'preco': preco,
      'dia': dia.toIso8601String(),
    };
  }

  factory Prejuizo.fromMap(Map<String, dynamic> map) {
    return Prejuizo(
      id: map['id'] ?? 0,
      dia: map['dia'] != null ? DateTime.parse(map['dia']) : DateTime.now(),
      nome: map['nome'] ?? '',
      descricao: map['descricao'],
      preco: map['preco'] ?? 0,
    );
  }

  static String encode(List<Prejuizo> prejuizo) => json.encode(
    prejuizo.map<Map<String, dynamic>>((p) => p.toMap()).toList(),
  );

  static List<Prejuizo> decode(String prejuizoJson) =>
      (json.decode(prejuizoJson) as List<dynamic>)
          .map<Prejuizo>((item) => Prejuizo.fromMap(item))
          .toList();
}
