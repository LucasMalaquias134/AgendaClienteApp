import 'package:agendacliente/ajudantes/appbargeral.dart';
import 'package:agendacliente/ajudantes/cores.dart';
import 'package:agendacliente/ajudantes/drawergeral.dart';
import 'package:agendacliente/ajudantes/textfieldajudante.dart';
import 'package:agendacliente/controle/passwordcontroller.dart';
import 'package:agendacliente/controle/usercontroller.dart';
import 'package:agendacliente/modelo/classes/user.dart';
import 'package:agendacliente/modelo/local_storage_service.dart';
import 'package:agendacliente/modelo/singleton.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'dart:io';

class Configuracao extends StatefulWidget {
  const new({super.key});

  @override
  State<Configuracao> createState() => _ConfiguracaoState();
}

class _ConfiguracaoState extends State<Configuracao> {
  TextEditingController namecontroller = TextEditingController();
  TextEditingController emailcontroller = TextEditingController();
  TextEditingController passwordcontroller = TextEditingController();

  bool isSwitched = (PrefsService.instance.cor == 1) ? false : true;
  bool isSwitched2 = (PrefsService.instance.senha == null) ? false : true;

  User usuario = User(cor: 1);

  final formKey = GlobalKey<FormState>();
  final formKey2 = GlobalKey<FormState>();

  bool carregando = true;

  String? imagemSelecionada;
  final ImagePicker picker = ImagePicker();

  Future<void> _pegarImagem() async {
    final XFile? arquivo = await picker.pickImage(source: ImageSource.gallery);
    if (arquivo != null) {
      final String caminhoImagem = arquivo.path;
      await Usercontroller.salvarImg(caminhoImagem);

      setState(() {
        imagemSelecionada = caminhoImagem;
        usuario.urlImage = imagemSelecionada;
      });
    }
  }

  Future<void> carregarDados() async {
    try {
      User usuarioAchado =
          (await LocalStorageService.carregarUsuario()) ?? (User(cor: 1));
      setState(() {
        usuario = usuarioAchado;
        namecontroller.text = usuario.name ?? '';
        emailcontroller.text = usuario.email ?? '';
        passwordcontroller.text = PrefsService.instance.senha ?? '';
        carregando = false;
      });
    } catch (e) {
      print("Sem dados persistidos ( metodo carregar dados ) $e");
    }
  }

  @override
  void dispose() {
    namecontroller.dispose();
    emailcontroller.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    carregarDados();
  }

  void enviar() async {
    if (formKey.currentState!.validate()) {
      bool resultado = await Usercontroller.salvarUser(
        namecontroller.text,
        emailcontroller.text,
      );

      if (resultado) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Salvo Com sucesso'),
            backgroundColor: Colors.green,
          ),
        );
        setState(() {
          usuario.name = namecontroller.text;
          usuario.email = emailcontroller.text;
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Algo de Errado, tente de novo'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void enviar2() async {
    if (formKey2.currentState!.validate()) {
      bool resultado = await Passwordcontroller.salvarSenha(
        passwordcontroller.text,
      );
      if (resultado) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Salvo Com sucesso'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Algo deu errado, tente novamente'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Preencha o campo da senha ou desative a segurança'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> editarFoto(BuildContext context) async {
    final int? confirmado = await showDialog<int>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: (PrefsService.instance.cor == 1)
              ? Color.fromARGB(255, 36, 23, 76)
              : Colors.white,
          title: Text(
            'Editar Foto',
            style: TextStyle(
              color: (PrefsService.instance.cor == 1)
                  ? Colors.white
                  : Colors.black,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            'Deseja editar sua foto?',
            style: TextStyle(
              color: (PrefsService.instance.cor == 1)
                  ? Colors.white
                  : Colors.black,
              fontSize: 16,
            ),
          ),
          actions: <Widget>[
            TextButton(
              style: FilledButton.styleFrom(
                foregroundColor: Color.fromARGB(255, 0, 106, 245),
              ),
              onPressed: () => Navigator.of(context).pop(1),
              child: Text('Cancelar'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Color.fromARGB(255, 0, 106, 245),
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.of(context).pop(2),
              child: Text('Editar'),
            ),
          ],
        );
      },
    );

    if (confirmado == 2) {
      _pegarImagem();
    }
  }

  Future<void> apagaFoto(BuildContext context) async {
    final bool? confirmado = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: (PrefsService.instance.cor == 1)
              ? Color.fromARGB(255, 36, 23, 76)
              : Colors.white,
          title: Text(
            'Deletar Foto',
            style: TextStyle(
              color: (PrefsService.instance.cor == 1)
                  ? Colors.white
                  : Colors.black,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            'Deseja realmente apagar sua foto?',
            style: TextStyle(
              color: (PrefsService.instance.cor == 1)
                  ? Colors.white
                  : Colors.black,
              fontSize: 16,
            ),
          ),
          actions: <Widget>[
            TextButton(
              style: FilledButton.styleFrom(
                foregroundColor: Color.fromARGB(255, 0, 106, 245),
              ),
              onPressed: () => Navigator.of(context).pop(false),
              child: Text('Cancelar'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Color.fromARGB(255, 0, 106, 245),
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.of(context).pop(true),
              child: Text('Apagar'),
            ),
          ],
        );
      },
    );

    if (confirmado == true) {
      bool resultado = await Usercontroller.apagarImg();
      if (resultado) {
        setState(() {
          usuario.urlImage = '';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    Map<String, Color> cores = corAjuda.getMetod(PrefsService.instance.cor);
    return Scaffold(
      backgroundColor: cores['corDeFundoPrincipal'],
      body: carregando
          ? Center(
              child: Padding(
                padding: EdgeInsetsGeometry.all(50),
                child: LinearProgressIndicator(
                  color: cores['corDeBotao'],
                  backgroundColor: Colors.transparent,
                ),
              ),
            )
          : Center(
              child: Padding(
                padding: EdgeInsetsGeometry.all(10),
                child: ListView(
                  children: [
                    Stack(
                      clipBehavior: Clip.none,
                      alignment: Alignment.center,
                      children: [
                        Column(
                          children: [
                            Container(
                              height: 75,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  PopupMenuButton<String>(
                                    color: cores['corDeFundo3'],
                                    iconColor: cores['corDeTexto'],
                                    position: PopupMenuPosition.under,
                                    onSelected: (String opcao) async {
                                      switch (opcao) {
                                        case '1':
                                          editarFoto(context);
                                          break;
                                        case '2':
                                          apagaFoto(context);
                                          break;
                                        // case '3':
                                        //   //Tem que apagar isso e la no LocaLStorageService tambem------------------------------------------------------------------------------------------------------------------------------------
                                        //   bool resultado =
                                        //       await LocalStorageService.clearAll();
                                        //   if (resultado) {
                                        //     print('Deu certo');
                                        //   } else {
                                        //     print('Deu Errado');
                                        //   }
                                        //   break;
                                      }
                                    },
                                    itemBuilder: (BuildContext context) => [
                                      PopupMenuItem<String>(
                                        value: '1',
                                        child: ListTile(
                                          leading: Icon(
                                            Icons.edit,
                                            color: cores['corDeTexto'],
                                          ),
                                          title: Text(
                                            'Editar Foto',
                                            style: TextStyle(
                                              color: cores['corDeTexto'],
                                            ),
                                          ),
                                          contentPadding: EdgeInsets.zero,
                                        ),
                                      ),
                                      PopupMenuItem<String>(
                                        value: '2',
                                        child: ListTile(
                                          leading: Icon(
                                            Icons.delete,
                                            color: Colors.red,
                                          ),
                                          title: Text(
                                            'Excluir Foto',
                                            style: TextStyle(color: Colors.red),
                                          ),
                                          contentPadding: EdgeInsets.zero,
                                        ),
                                      ),
                                      // PopupMenuDivider(),
                                      // PopupMenuItem<String>(
                                      //   value: '3',
                                      //   child: ListTile(
                                      //     leading: Icon(
                                      //       Icons.delete,
                                      //       color: Colors.red,
                                      //     ),
                                      //     title: Text(
                                      //       'ClearAll',
                                      //       style: TextStyle(color: Colors.red),
                                      //     ),
                                      //     contentPadding: EdgeInsets.zero,
                                      //   ),
                                      // ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              height: 65,
                              decoration: BoxDecoration(
                                color: cores['corDeFundo2'],
                                borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(15),
                                ),
                              ),
                            ),
                            Container(
                              decoration: BoxDecoration(
                                color: cores['corDeFundo2'],
                                borderRadius: BorderRadius.vertical(
                                  bottom: Radius.circular(15),
                                ),
                              ),
                              //MUDA A COR AQUIIIIII

                              child: Padding(
                                padding: EdgeInsetsGeometry.all(10),
                                child: Form(
                                  key: formKey,
                                  child: Column(
                                    children: [
                                      Textfieldajudante(
                                        temaEscuro:
                                            (PrefsService.instance.cor == 1)
                                            ? false
                                            : true,
                                        placeHolder: 'Nome',
                                        labelFlutante: true,
                                        placeHolder2: usuario.name,
                                        controller: namecontroller,
                                      ),
                                      SizedBox(height: 20),
                                      Textfieldajudante(
                                        temaEscuro:
                                            (PrefsService.instance.cor == 1)
                                            ? false
                                            : true,
                                        placeHolder: 'Email',
                                        labelFlutante: true,
                                        placeHolder2: usuario.email,
                                        controller: emailcontroller,
                                        validador: (p0) {
                                          if (p0 == null || p0.trim().isEmpty) {
                                            return null;
                                          }
                                          final text = p0.trim();
                                          if (text.length < 3) {
                                            return 'O e-mail deve ter pelo menos 3 caracteres';
                                          }
                                          final emailRegex = RegExp(
                                            r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                                          );
                                          if (!emailRegex.hasMatch(text)) {
                                            return 'Digite um e-mail válido';
                                          }
                                          return null;
                                        },
                                      ),
                                      SizedBox(height: 20),
                                      ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: cores['corDeBotao'],
                                          foregroundColor: Colors.white,
                                        ),
                                        onPressed: enviar,
                                        child: Text('Salvar alterações'),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        /*  */
                        Positioned(
                          top: 15,
                          child: CircleAvatar(
                            radius: 60,
                            backgroundColor: cores['corDeFundo2'],
                            child:
                                usuario.urlImage == null ||
                                    usuario.urlImage!.isEmpty
                                ? Icon(
                                    Icons.person,
                                    size: 50,
                                    color: cores['corDeTexto'],
                                  )
                                : ClipOval(
                                    child: SizedBox(
                                      width: 110,
                                      height: 110,
                                      child: Image.file(
                                        File(usuario.urlImage!),
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 20),
                    Container(
                      padding: EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: cores['corDeFundo2'],
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: Icon(
                              Icons.color_lens,
                              color: cores['corDeTexto'],
                              size: 30,
                            ),
                            title: Text(
                              "Tema Do App",
                              style: TextStyle(
                                color: cores['corDeTexto'],
                                fontSize: 25,
                              ),
                            ),
                          ),
                          Row(
                            children: [
                              Switch(
                                value: isSwitched,
                                onChanged: (bool novoValor) async {
                                  bool resultado =
                                      await Usercontroller.salvarCor(
                                        novoValor ? 2 : 1,
                                      );
                                  if (resultado) {
                                    setState(() {
                                      isSwitched = novoValor;
                                      PrefsService.instance.cor = novoValor
                                          ? 2
                                          : 1;
                                    });
                                  }
                                },
                                activeThumbColor: Color.fromARGB(
                                  255,
                                  63,
                                  81,
                                  181,
                                ),
                              ),
                              Text(
                                isSwitched ? "Claro" : "Escuro",
                                style: TextStyle(
                                  color: cores['corDeTexto'],
                                  fontSize: 20,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 20),
                    Container(
                      padding: EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: cores['corDeFundo2'],
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: Icon(
                              Icons.shield,
                              color: cores['corDeTexto'],
                              size: 30,
                            ),
                            title: Text(
                              "Segurança",
                              style: TextStyle(
                                color: cores['corDeTexto'],
                                fontSize: 25,
                              ),
                            ),
                          ),
                          Row(
                            children: [
                              Switch(
                                value: isSwitched2,
                                onChanged: (bool novoValor) async {
                                  if (novoValor == false) {
                                    bool resultado =
                                        await Passwordcontroller.apagaSenha();
                                    passwordcontroller.text = '';
                                    if (resultado == false) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'Algo deu errado, tente novamente',
                                          ),
                                          backgroundColor: Colors.red,
                                        ),
                                      );
                                    }
                                  }
                                  setState(() {
                                    isSwitched2 = novoValor;
                                  });
                                },
                                activeThumbColor: Color.fromARGB(
                                  255,
                                  63,
                                  81,
                                  181,
                                ),
                              ),
                              Text(
                                isSwitched2 ? "Ativado" : "Desativado",
                                style: TextStyle(
                                  color: cores['corDeTexto'],
                                  fontSize: 20,
                                ),
                              ),
                            ],
                          ),
                          if (isSwitched2) ...[
                            SizedBox(height: 15),
                            Form(
                              key: formKey2,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Textfieldajudante(
                                    temaEscuro: (PrefsService.instance.cor == 1)
                                        ? false
                                        : true,
                                    placeHolder: 'Senha',
                                    placeHolder2: passwordcontroller.text,
                                    eSenha: true,
                                    controller: passwordcontroller,
                                    validador: (p0) {
                                      if (p0 == null || p0.trim().isEmpty) {
                                        return 'É necessário preencher esse campo!';
                                      }
                                      return null;
                                    },
                                  ),
                                  SizedBox(height: 15),
                                  ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: cores['corDeBotao'],
                                      foregroundColor: Colors.white,
                                    ),
                                    onPressed: enviar2,
                                    child: Text('Salvar Senha'),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
      drawer: Drawergeral(),
      appBar: Appbargeral(titulo: 'Configurações'),
    );
  }
}
