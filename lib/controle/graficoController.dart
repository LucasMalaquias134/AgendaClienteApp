import 'package:agendacliente/modelo/local_storage_service.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

class Graficocontroller {
  static Future<List<FlSpot>> listaValores(int valor, int selecionado) async {
    try {
      List<dynamic> lista = [];
      DateTime diaAtual = DateTime.now();

      switch (selecionado) {
        case 0:
          lista = await LocalStorageService.carregarSaldos();
          break;
        case 1:
          lista = await LocalStorageService.carregarLucros();
          break;
        case 2:
          lista = await LocalStorageService.carregarPrejuizos();
          break;
      }

      List<FlSpot> retornarLista(List<dynamic> lista) {
        final Map<DateTime, double> agrupado = {};

        for (var item in lista) {
          DateTime apenasDia = DateTime(
            item.dia.year,
            item.dia.month,
            item.dia.day,
          );
          agrupado[apenasDia] = (agrupado[apenasDia] ?? 0) + item.preco;
        }
        double interacao = -1;
        return agrupado.entries.map((e) {
          interacao++;
          return FlSpot(interacao, e.value);
        }).toList();
      }

      List<FlSpot> retornarListaParaSaldo(List<dynamic> lista) {
        double interacao = -1;
        return lista.map((e) {
          interacao++;
          return FlSpot(interacao, e.saldo);
        }).toList();
      }

      int valorMaximo = 18;

      List<FlSpot> retornarFlSpotCompleto(
        List<dynamic> lista2,
        Duration duracao,
      ) {
        List<dynamic> listaDinamica = lista2
            .where(
              (element) =>
                  (element.dia.isAfter(diaAtual.subtract(duracao)) &&
                  element.dia.isBefore(diaAtual)),
            )
            .toList();

        listaDinamica.sort((a, b) => a.dia.compareTo(b.dia));

        if (listaDinamica.length <= valorMaximo) {
          if (selecionado == 0) {
            return retornarListaParaSaldo(listaDinamica);
          } else {
            return retornarLista(listaDinamica);
          }
        }

        List<dynamic> listaDinamicaCortada = [];

        double passo = (listaDinamica.length - 1) / (valorMaximo - 1);

        for (int i = 0; i < valorMaximo; i++) {
          int indice = (i * passo).round();
          listaDinamicaCortada.add(listaDinamica[indice]);
        }

        if (selecionado == 0) {
          return retornarListaParaSaldo(listaDinamicaCortada);
        } else {
          return retornarLista(listaDinamicaCortada);
        }
      }

      switch (valor) {
        case 0: //Essa Semana
          return retornarFlSpotCompleto(lista, Duration(days: 7));

        case 1: //Semana Passada
          return retornarFlSpotCompleto(lista, Duration(days: 14));
        case 2: //Esse mês

          List<dynamic> listaDinamica = lista
              .where(
                (element) =>
                    (element.dia.year == diaAtual.year &&
                    element.dia.month == diaAtual.month),
              )
              .toList();

          listaDinamica.sort((a, b) => a.dia.compareTo(b.dia));

          if (listaDinamica.length <= valorMaximo) {
            if (selecionado == 0) {
              return retornarListaParaSaldo(listaDinamica);
            } else {
              return retornarLista(listaDinamica);
            }
          }

          List<dynamic> listaDinamicaCortada = [];

          double passo = (listaDinamica.length - 1) / (valorMaximo - 1);

          for (int i = 0; i < valorMaximo; i++) {
            int indice = (i * passo).round();
            listaDinamicaCortada.add(listaDinamica[indice]);
          }

          if (selecionado == 0) {
            return retornarListaParaSaldo(listaDinamicaCortada);
          } else {
            return retornarLista(listaDinamicaCortada);
          }
        case 3: //Mês passado
          return retornarFlSpotCompleto(lista, Duration(days: 60));
        case 4: //Ultimos 3 meses
          return retornarFlSpotCompleto(lista, Duration(days: 90));
        case 5: //Ultimos 4 meses
          return retornarFlSpotCompleto(lista, Duration(days: 120));
        case 6: //Ultimos 5 meses
          return retornarFlSpotCompleto(lista, Duration(days: 150));
        case 7: //Ultimo 6 meses
          return retornarFlSpotCompleto(lista, Duration(days: 180));
        case 8: //Esse ano

          List<dynamic> listaDinamica = lista
              .where((element) => (element.dia.year == diaAtual.year))
              .toList();

          listaDinamica.sort((a, b) => a.dia.compareTo(b.dia));

          if (listaDinamica.length <= valorMaximo) {
            if (selecionado == 0) {
              return retornarListaParaSaldo(listaDinamica);
            } else {
              return retornarLista(listaDinamica);
            }
          }

          List<dynamic> listaDinamicaCortada = [];

          double passo = (listaDinamica.length - 1) / (valorMaximo - 1);

          for (int i = 0; i < valorMaximo; i++) {
            int indice = (i * passo).round();
            listaDinamicaCortada.add(listaDinamica[indice]);
          }
          if (selecionado == 0) {
            return retornarListaParaSaldo(listaDinamicaCortada);
          } else {
            return retornarLista(listaDinamicaCortada);
          }
        case 9: //Tudo
          lista.sort((a, b) => a.dia.compareTo(b.dia));

          if (lista.length <= valorMaximo) {
            if (selecionado == 0) {
              return retornarListaParaSaldo(lista);
            } else {
              return retornarLista(lista);
            }
          }

          List<dynamic> listaCortada = [];

          double passo = (lista.length - 1) / (valorMaximo - 1);

          for (int i = 0; i < valorMaximo; i++) {
            int indice = (i * passo).round();
            listaCortada.add(lista[indice]);
          }

          if (selecionado == 0) {
            return retornarListaParaSaldo(listaCortada);
          } else {
            return retornarLista(listaCortada);
          }
      }
      return [];
    } catch (e) {
      print(e);
      return [];
    }
  }

  static Future<List<String>> listaDias(int valor, int selecionado) async {
    try {
      List<dynamic> lista = [];
      DateTime diaAtual = DateTime.now();

      switch (selecionado) {
        case 0:
          lista = await LocalStorageService.carregarSaldos();
          break;
        case 1:
          lista = await LocalStorageService.carregarLucros();
          break;
        case 2:
          lista = await LocalStorageService.carregarPrejuizos();
          break;
      }

      int valorMaximo = 18;

      List<String> retornarListStringCompleto(
        List<dynamic> lista2,
        Duration duracao,
      ) {
        List<dynamic> listaDinamica = lista2
            .where(
              (element) =>
                  (element.dia.isAfter(diaAtual.subtract(duracao)) &&
                  element.dia.isBefore(diaAtual)),
            )
            .toList();

        listaDinamica.sort((a, b) => a.dia.compareTo(b.dia));

        if (listaDinamica.length <= valorMaximo) {
          return listaDinamica
              .map((e) => DateFormat('dd/MM').format(e.dia))
              .toSet()
              .toList();
        }

        List<dynamic> listaDinamicaCortada = [];

        double passo = (listaDinamica.length - 1) / (valorMaximo - 1);

        for (int i = 0; i < valorMaximo; i++) {
          int indice = (i * passo).round();
          listaDinamicaCortada.add(listaDinamica[indice]);
        }

        return listaDinamicaCortada
            .map((e) => DateFormat('dd/MM').format(e.dia))
            .toSet()
            .toList();
      }

      switch (valor) {
        case 0: //Essa Semana
          return retornarListStringCompleto(lista, Duration(days: 7));
        case 1: //Semana Passada
          return retornarListStringCompleto(lista, Duration(days: 14));
        case 2: //Esse mês
          List<dynamic> listaDinamica = lista
              .where(
                (element) =>
                    (element.dia.year == diaAtual.year &&
                    element.dia.month == diaAtual.month),
              )
              .toList();
          listaDinamica.sort((a, b) => a.dia.compareTo(b.dia));
          if (listaDinamica.length <= valorMaximo) {
            return listaDinamica
                .map((e) => DateFormat('dd/MM').format(e.dia))
                .toSet()
                .toList();
          }
          List<dynamic> listaDinamicaCortada = [];
          double passo = (listaDinamica.length - 1) / (valorMaximo - 1);
          for (int i = 0; i < valorMaximo; i++) {
            int indice = (i * passo).round();
            listaDinamicaCortada.add(listaDinamica[indice]);
          }
          return listaDinamicaCortada
              .map((e) => DateFormat('dd/MM').format(e.dia))
              .toSet()
              .toList();
        case 3: //Mês passado
          return retornarListStringCompleto(lista, Duration(days: 60));
        case 4: //Ultimos 3 meses
          return retornarListStringCompleto(lista, Duration(days: 90));
        case 5: //Ultimos 4 meses
          return retornarListStringCompleto(lista, Duration(days: 120));
        case 6: //Ultimos 5 meses
          return retornarListStringCompleto(lista, Duration(days: 150));
        case 7: //Ultimo 6 meses
          return retornarListStringCompleto(lista, Duration(days: 180));
        case 8: //Esse ano
          List<dynamic> listaDinamica = lista
              .where((element) => (element.dia.year == diaAtual.year))
              .toList();
          listaDinamica.sort((a, b) => a.dia.compareTo(b.dia));
          if (listaDinamica.length <= valorMaximo) {
            return listaDinamica
                .map((e) => DateFormat('dd/MM').format(e.dia))
                .toSet()
                .toList();
          }
          List<dynamic> listaDinamicaCortada = [];
          double passo = (listaDinamica.length - 1) / (valorMaximo - 1);
          for (int i = 0; i < valorMaximo; i++) {
            int indice = (i * passo).round();
            listaDinamicaCortada.add(listaDinamica[indice]);
          }
          return listaDinamicaCortada
              .map((e) => DateFormat('dd/MM').format(e.dia))
              .toSet()
              .toList();
        case 9: //Tudo
          lista.sort((a, b) => a.dia.compareTo(b.dia));
          if (lista.length <= valorMaximo) {
            return lista
                .map((e) => DateFormat('dd/MM').format(e.dia))
                .toSet()
                .toList();
          }
          List<dynamic> listaCortada = [];
          double passo = (lista.length - 1) / (valorMaximo - 1);
          for (int i = 0; i < valorMaximo; i++) {
            int indice = (i * passo).round();
            listaCortada.add(lista[indice]);
          }
          return listaCortada
              .map((e) => DateFormat('dd/MM').format(e.dia))
              .toSet()
              .toList();
      }
      return [];
    } catch (e) {
      print(e);
      return [];
    }
  }
}
