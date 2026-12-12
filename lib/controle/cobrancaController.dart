import 'package:agendacliente/controle/lucroController.dart';
import 'package:agendacliente/modelo/classes/cobranca.dart';
import 'package:agendacliente/modelo/classes/lucro.dart';
import 'package:agendacliente/modelo/local_storage_service.dart';
import 'package:table_calendar/table_calendar.dart';

class Cobrancacontroller {
  static Future<List<Cobranca>> carregarCobrancas(
    String? pesquisa,
    int valor,
  ) async {
    try {
      List<Cobranca> listaCobranca =
          await LocalStorageService.carregarCobranca();

      if (pesquisa != null && pesquisa.trim().isNotEmpty) {
        listaCobranca = listaCobranca
            .where(
              (element) =>
                  element.nome.toLowerCase().contains(pesquisa.toLowerCase()),
            )
            .toList();
      }
      switch (valor) {
        case 0: //Não Ordernar
          return listaCobranca;

        case 1: //Maior Preço
          listaCobranca.sort((a, b) => b.preco.compareTo(a.preco));
          break;
        case 2: //Menor Preço
          listaCobranca.sort((a, b) => a.preco.compareTo(b.preco));
          break;
        case 3: //Maior Número de Parcela
          listaCobranca.sort((a, b) => b.parcelas.compareTo(a.parcelas));
          break;
        case 4: //Menor Número de Parcela
          listaCobranca.sort((a, b) => a.preco.compareTo(b.preco));
          break;
        case 5: //Maior número de Parcelas Pagas
          listaCobranca.sort(
            (a, b) => b.parcelasPagas.compareTo(a.parcelasPagas),
          );
          break;
        case 6: //Menor número de Parcelas Pagas
          listaCobranca.sort(
            (a, b) => a.parcelasPagas.compareTo(b.parcelasPagas),
          );
          break;
        case 7: //Parcelados
          listaCobranca = listaCobranca
              .where((element) => element.parcelas > 1)
              .toList();
          break;
        case 8: //Não Parcelados
          listaCobranca = listaCobranca
              .where((element) => element.parcelas == 1)
              .toList();
          break;
      }
      return listaCobranca;
    } catch (e) {
      print(e);
      return [];
    }
  }

  static Future<List<Cobranca>> carregarCobrancasEspecificas(
    DateTime dia,
  ) async {
    try {
      List<Cobranca> listaCobranca =
          await LocalStorageService.carregarCobranca();

      List<Cobranca> listaASerEnviada = listaCobranca
          .where(
            (element) =>
                (element.diaSerPago.any((element) => isSameDay(dia, element)) ||
                isSameDay(element.diaFoiPedido, dia)),
          )
          .toList();
      return listaASerEnviada;
    } catch (e) {
      print(e);
      return [];
    }
  }

  static Future<bool> criarCobrancas(
    int idAgenda,
    List<DateTime> diaSerPago,
    DateTime diaFoiPedido,
    int parcelas,
    int parcelasPagas,
    double preco,
    String nome,
    String? descricao,
    bool automatico,
  ) async {
    try {
      List<Cobranca> listaCobrancas =
          await LocalStorageService.carregarCobranca();

      List<DateTime> diasUnicos = diaSerPago
          .map((d) => DateTime(d.year, d.month, d.day))
          .toSet()
          .toList();

      if (diasUnicos.length != diaSerPago.length) {
        return false;
      }

      Cobranca cobranca = Cobranca(
        id: DateTime.now().millisecondsSinceEpoch,
        idAgenda: idAgenda,
        diaSerPago: diaSerPago,
        diaFoiPedido: diaFoiPedido,
        parcelas: parcelas,
        parcelasPagas: parcelasPagas,
        preco: preco,
        nome: nome,
        descricao: descricao,
        automatico: automatico,
      );
      listaCobrancas.add(cobranca);
      await LocalStorageService.salvarCobranca(listaCobrancas);
      await Cobrancacontroller.olharOsAutomatico();
      return true;
    } catch (e) {
      print(e);
      return false;
    }
  }

  static Future<bool> editarCobranca(
    int id,
    int? parcelasPagas,
    bool? cobrarAutomatico,
  ) async {
    try {
      List<Cobranca> listaCobrancas =
          await LocalStorageService.carregarCobranca();

      Cobranca cobrancaAchada = listaCobrancas.firstWhere(
        (element) => element.id == id,
      );

      if (parcelasPagas != null) {
        cobrancaAchada.parcelasPagas = parcelasPagas;
      }
      if (cobrarAutomatico != null) {
        cobrancaAchada.automatico = cobrarAutomatico;
      }
      await LocalStorageService.salvarCobranca(listaCobrancas);
      await Cobrancacontroller.olharOsAutomatico();
      return true;
    } catch (e) {
      print(e);
      return false;
    }
  }

  static Future<bool> apagarCobranca(int id) async {
    try {
      List<Cobranca> listaCobranca =
          await LocalStorageService.carregarCobranca();

      listaCobranca.removeWhere((element) => element.id == id);

      await LocalStorageService.salvarCobranca(listaCobranca);
      return true;
    } catch (e) {
      print(e);
      return false;
    }
  }

  static Future<void> olharOsAutomatico() async {
    try {
      List<Cobranca> listaCobranca =
          await LocalStorageService.carregarCobranca();

      List<Lucro> listaLucro = await LocalStorageService.carregarLucros();

      listaCobranca.forEach((element) async {
        if (element.automatico) {
          int ajuda = element.parcelasPagas;

          for (var i = 0; i < ajuda; i++) {
            bool resultado = !listaLucro.any(
              (element2) =>
                  isSameDay(element2.dia, element.diaSerPago[i]) &&
                  element2.criadoPorCobranca == element.id,
            );

            if (resultado) {
              bool resultado2 = await Lucrocontroller.salvarLucro(
                element.diaSerPago[i],
                element.nome,
                'Lucro Criado por Cobrança,Cobrança: ${element.nome}',
                element.preco / element.parcelas,
                element.id,
              );
              if (resultado2) {
                element.parcelasPagas++;
              }
            }
          }
        }
      });

      List<Cobranca> listaCobrancaNova =
          await Cobrancacontroller.apagaAutomatico();
      await LocalStorageService.salvarCobranca(listaCobrancaNova);
    } catch (e) {
      print('olaaa to aqui olha automatico $e');
      return;
    }
  }

  static Future<List<Cobranca>> apagaAutomatico() async {
    try {
      List<Cobranca> listaCobranca =
          await LocalStorageService.carregarCobranca();

      List<int> listaId = [];

      listaCobranca.forEach((element) {
        if (element.parcelas == element.parcelasPagas && element.automatico) {
          listaId.add(element.id);
        }
      });

      listaId.forEach((element) {
        listaCobranca.removeWhere((element2) => element2.id == element);
      });

      await LocalStorageService.salvarCobranca(listaCobranca);
      return listaCobranca;
    } catch (e) {
      print(e);
      return [];
    }
  }

  static Future<bool> verificaSeExiste(int id) async {
    try {
      List<Cobranca> listaCobranca =
          await LocalStorageService.carregarCobranca();

      if (listaCobranca.any((element) => element.id == id)) {
        return true;
      }

      return false;
    } catch (e) {
      print(e);
      return false;
    }
  }
}
