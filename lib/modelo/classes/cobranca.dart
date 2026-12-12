import 'dart:convert';

class Cobranca {
  final int id;
  final int idAgenda;
  final List<DateTime> diaSerPago;
  final DateTime diaFoiPedido;
  final int parcelas;
  int parcelasPagas;
  final double preco;
  final String nome;
  final String? descricao;
  bool automatico;

  Cobranca({
    required this.id,
    required this.idAgenda,
    required this.diaSerPago,
    required this.diaFoiPedido,
    required this.parcelas,
    required this.parcelasPagas,
    required this.preco,
    required this.nome,
    required this.descricao,
    required this.automatico,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'idAgenda': idAgenda,
      'diaSerPago': diaSerPago.map((dia) => dia.toIso8601String()).toList(),
      'diaFoiPedido': diaFoiPedido.toIso8601String(),
      'parcelas': parcelas,
      'parcelasPagas': parcelasPagas,
      'preco': preco,
      'nome': nome,
      'descricao': descricao,
      'automatico': automatico,
    };
  }

  factory Cobranca.fromMap(Map<String, dynamic> map) {
    return Cobranca(
      id: map['id'] ?? 0,
      idAgenda: map['idAgenda'] ?? 0,
      diaSerPago: map['diaSerPago'] != null
          ? List<DateTime>.from(
              (map['diaSerPago'] as List).map((dia) => DateTime.parse(dia)),
            )
          : [],
      diaFoiPedido: (map['diaFoiPedido'] != null)
          ? DateTime.parse(map['diaFoiPedido'])
          : DateTime.now(),
      parcelas: map['parcelas'] ?? 1,
      parcelasPagas: map['parcelasPagas'] ?? 0,
      preco: map['preco'] ?? 0,
      nome: map['nome'] ?? '',
      descricao: map['descricao'],
      automatico: map['automatico'] ?? false,
    );
  }

  static String encode(List<Cobranca> lucro) =>
      json.encode(lucro.map<Map<String, dynamic>>((p) => p.toMap()).toList());

  static List<Cobranca> decode(String lucroJson) =>
      (json.decode(lucroJson) as List<dynamic>)
          .map<Cobranca>((item) => Cobranca.fromMap(item))
          .toList();
}
