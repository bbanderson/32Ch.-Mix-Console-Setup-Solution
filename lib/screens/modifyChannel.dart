import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:solution_4_setting/_legacy_widgets.dart';
import 'package:solution_4_setting/models/confirmLogOut.dart';
import 'package:solution_4_setting/models/crud.dart';
import 'package:solution_4_setting/screens/helpForModCh.dart';

class ModifyChannel extends StatefulWidget {
  const ModifyChannel({super.key, required this.email});

  final String email;

  @override
  State<ModifyChannel> createState() => _ModifyChannelState();
}

class _ModifyChannelState extends State<ModifyChannel> {

  int _selectedIndex = 0;

  IconData? _icon;

  String modifiedChannel = '';

  CrudMethods crudObj = CrudMethods();

  String? _error;

  final GlobalKey<FormState> _updateKey = GlobalKey<FormState>();


  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }


  void defaultSetting(BuildContext context, selectedDoc) {
    for (int i = 0; i < 25; i++) {
      crudObj.update(selectedDoc, {
        'name': this.modifiedChannel,
      }).then((result) {
        // dialogTrigger(context);
      }).catchError((e) {
        print(e);
      });
    }
  }


  Future<bool?> updateDialogName(BuildContext context, selectedDoc) async {
    return showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text('채널이름 변경하기', style: TextStyle(fontSize: 15.0)),
            content: Container(
              height: 125.0,
              width: 150.0,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Form(
                    key: _updateKey,
                    child: TextFormField(
                      validator: (String? value) {
                        if (value == null || value.isEmpty) {
                          return "이름을 입력해주세요!";
                        }
                        return null;
                      },
                      maxLength: 16,
                      decoration: InputDecoration(hintText: '변경 후 이름을 입력해주세요!'),
                      onChanged: (value) {
                        this.modifiedChannel = value;
                      },
                    ),
                  ),
                  SizedBox(height: 5.0),
                ],
              ),
            ),
            actions: <Widget>[
              FlatButton(
                child: Text('수정'),
                onPressed: () {
                  if (_updateKey.currentState?.validate() ?? false) {
                    Navigator.of(context).pop();
                    crudObj.update(selectedDoc, {
                      'name': this.modifiedChannel,
                    }).then((result) {
                      // dialogTrigger(context);
                    }).catchError((e) {
                      print(e);
                    });
                  }
                },
              ),
              FlatButton(
                child: Text('취소'),
                onPressed: () {
                  Navigator.of(context).pop();
                },
              )
            ],
          );
        });
  }

  Future<bool?> updateDialogIn(BuildContext context, selectedDoc) async {
    return showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text('Input채널 변경하기', style: TextStyle(fontSize: 15.0)),
            content: Container(
              height: 125.0,
              width: 150.0,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                Form(
                key: _updateKey,
                child: TextFormField(
                    validator: (String? value) {
                      if (value == null || value.isEmpty) {
                        return "채널을 입력해주세요!";
                      }
                      return null;
                    },
                    maxLength: 16,
                    decoration: InputDecoration(hintText: 'ex: n채널 n번'),
                onChanged: (value) {
                  this.modifiedChannel = value;
                },
              ),
            ),
            SizedBox(height: 5.0),
            ],
          ),
          ),
          actions: <Widget>[
            FlatButton(
              child: Text('수정'),
              onPressed: () {
                if (_updateKey.currentState?.validate() ?? false) {
                  Navigator.of(context).pop();
                  crudObj.update(selectedDoc, {
                    'In': this.modifiedChannel,
                  }).then((result) {
                    // dialogTrigger(context);
                  }).catchError((e) {
                    print(e);
                  });
                }
              },
            ),
          FlatButton(
          child: Text('취소'),
          onPressed: () {
          Navigator.of(context).pop();
          },
          )
          ]
          ,
          );
        });
  }

  Future<bool?> updateDialogOut(BuildContext context, selectedDoc) async {

    return showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text('Monitor채널 변경하기', style: TextStyle(fontSize: 15.0)),
            content: Container(
              height: 125,
              width: 150.0,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Form(
                    key: _updateKey,
                    child: TextFormField(
                      validator: (String? value) {
                        if (value == null || value.isEmpty) {
                          return "채널을 입력해주세요!";
                        }
                        return null;
                      },
                      maxLength: 16,
                      decoration: InputDecoration(hintText: 'ex: n채널 n번'),
                      onChanged: (value) {
                        this.modifiedChannel = value;
                      },
                    ),
                  ),
                  SizedBox(height: 5.0),
                ],
              ),
            ),
            actions: <Widget>[
              FlatButton(
                  child: Text('수정'),
                  onPressed: () {
                    if (_updateKey.currentState?.validate() ?? false) {
                      Navigator.of(context).pop();
                      crudObj.update(selectedDoc, {
                        'Out': this.modifiedChannel,
                      }).then((_) {
//                       dialogTrigger(context);
                      }).catchError((e) {
                        print(e);
                      });
                    } else {}
                  }),
              FlatButton(
                child: Text('취소'),
                onPressed: () {
                  Navigator.of(context).pop();
                },
              )
            ],
          );
        });
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery
        .of(context)
        .size;

    List<Widget> _selectedNavigationBarWidget = <Widget>[
      // Singer
      StreamBuilder(
          stream: FirebaseFirestore.instance.collection('channels').snapshots(),
          builder: (context, snapshot) {
            if (snapshot == null || !snapshot.hasData) {
//              _icon = Icons.cancel;
//            setState(() {
//              _icon = Icons.cancel;
//            });
              return Container(
                child: Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.redAccent),
                  ),
                ),
              );
            }
//          _icon = Icons.check_circle;
            return Center(
              child: CupertinoScrollbar(
                child: SingleChildScrollView(
                  child: Container(
//                  width: MediaQuery.of(context).size.width * 0.9,
                    child: Column(
                      children: <Widget>[
//                      Row(children: <Widget>[
//                        RaisedButton(child:Text('In'), onPressed: (){
//                          for (int i=0;i<26;i++){
//                          print('${snapshot.data!.docs[i+26]['name']} : ${snapshot.data!.docs[i]['In'].split('')}');
//                          }
//                          },
//                        ),
//                        RaisedButton(child: Text('Out'), onPressed: (){
//                          for (int i = 0; i < 26; i++) {
//                            print(snapshot.data!.docs[i]['Out']);
//                          }
//                        },
//                        )
//                      ],),
                        Container(
                          margin: EdgeInsets.all(10),
                          child: Center(
                            child: Text(
                              'Singer Category',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: (MediaQuery.of(context).size.width>1000)?30:15),
                            ),
                          ),
                        ),
                        Card(
                            child: Padding(
                              padding: const EdgeInsets.all(0.0),
                              child: Column(
                                children: <Widget>[
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment
                                        .spaceEvenly,
                                    children: <Widget>[
                                      Column(
                                        children: <Widget>[
                                          //Leader
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(snapshot.data!.docs[51]['name'],
                                              textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogName(context,
                                                    snapshot.data!.docs[51]
                                                        .id);
                                              },),
                                          ),
                                          //S1
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(snapshot.data!.docs[36]['name'],
                                              textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogName(context,
                                                    snapshot.data!.docs[36]
                                                        .id);
                                              },),
                                          ),
                                          //S2
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(snapshot.data!.docs[38]['name'],
                                              textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogName(context,
                                                    snapshot.data!.docs[38]
                                                        .id);
                                              },),
                                          ),
                                          //S3
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(snapshot.data!.docs[39]['name'],
                                              textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogName(context,
                                                    snapshot.data!.docs[39]
                                                        .id);
                                              },),
                                          ),
                                          //S4
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(snapshot.data!.docs[40]['name'],
                                              textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogName(context,
                                                    snapshot.data!.docs[40]
                                                        .id);
                                              },),
                                          ),
                                          //S5
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(snapshot.data!.docs[41]['name'],
                                              textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogName(context,
                                                    snapshot.data!.docs[41]
                                                        .id);
                                              },),
                                          ),
                                          //S6
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(snapshot.data!.docs[42]['name'],
                                              textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogName(context,
                                                    snapshot.data!.docs[42]
                                                        .id);
                                              },),
                                          ),
                                          //S7
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(snapshot.data!.docs[43]['name'],
                                              textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogName(context,
                                                    snapshot.data!.docs[43]
                                                        .id);
                                              },),
                                          ),
                                          //S8
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(snapshot.data!.docs[44]['name'],
                                              textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogName(context,
                                                    snapshot.data!.docs[44]
                                                        .id);
                                              },),
                                          ),
                                          //S9
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(snapshot.data!.docs[45]['name'],
                                              textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogName(context,
                                                    snapshot.data!.docs[45]
                                                        .id);
                                              },),
                                          ),
                                          //S10
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(snapshot.data!.docs[37]['name'],
                                              textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogName(context,
                                                    snapshot.data!.docs[37]
                                                        .id);
                                              },),
                                          ),
                                        ],
                                      ),
                                      Column(
                                        children: <Widget>[
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(
                                              snapshot.data!.docs[25]['In'],
                                              textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogIn(context,
                                                    snapshot.data!.docs[25]
                                                        .id);
                                              },),
                                          ),
                                          //S1
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(
                                              snapshot.data!.docs[10]['In'],
                                              textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogIn(context,
                                                    snapshot.data!.docs[10]
                                                        .id);
                                              },),
                                          ),
                                          //S2
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(
                                              snapshot.data!.docs[12]['In'],
                                              textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogIn(context,
                                                    snapshot.data!.docs[12]
                                                        .id);
                                              },),
                                          ),
                                          //S3
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(
                                              snapshot.data!.docs[13]['In'],
                                              textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogIn(context,
                                                    snapshot.data!.docs[13]
                                                        .id);
                                              },),
                                          ),
                                          //S4
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(
                                              snapshot.data!.docs[14]['In'],
                                              textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogIn(context,
                                                    snapshot.data!.docs[14]
                                                        .id);
                                              },),
                                          ),
                                          //S5
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(
                                              snapshot.data!.docs[15]['In'],
                                              textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogIn(context,
                                                    snapshot.data!.docs[15]
                                                        .id);
                                              },),
                                          ),
                                          //S6
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(
                                              snapshot.data!.docs[16]['In'],
                                              textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogIn(context,
                                                    snapshot.data!.docs[16]
                                                        .id);
                                              },),
                                          ),
                                          //S7
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(
                                              snapshot.data!.docs[17]['In'],
                                              textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogIn(context,
                                                    snapshot.data!.docs[17]
                                                        .id);
                                              },),
                                          ),
                                          //S8
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(
                                              snapshot.data!.docs[18]['In'],
                                              textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogIn(context,
                                                    snapshot.data!.docs[18]
                                                        .id);
                                              },),
                                          ),
                                          //S9
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(
                                              snapshot.data!.docs[19]['In'],
                                              textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogIn(context,
                                                    snapshot.data!.docs[19]
                                                        .id);
                                              },),
                                          ),
                                          //S10
                                          Container(
                                            width : size.width * 0.25,
                                            child: FlatButton(child: Text(
                                              snapshot.data!.docs[11]['In'],
                                              textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogIn(context,
                                                    snapshot.data!.docs[11]
                                                        .id);
                                              },),
                                          ),
                                        ],
                                      ),
                                      Column(
                                        mainAxisSize: MainAxisSize.min,
                                        mainAxisAlignment: MainAxisAlignment
                                            .start,
                                        crossAxisAlignment: CrossAxisAlignment
                                            .start,
                                        children: <Widget>[
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(
                                              snapshot.data!.docs[25]['Out'],
                                              textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogOut(context,
                                                    snapshot.data!.docs[25]
                                                        .id);
                                              },),
                                          ),
                                          //S1
                                          Container(
                                          width: size.width * 0.25,
                                            child: FlatButton(child: Text(
                                              snapshot.data!.docs[10]['Out'],
                                              textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogOut(context,
                                                    snapshot.data!.docs[10]
                                                        .id);
                                              },),
                                          ),
                                          //S2
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(
                                              snapshot.data!.docs[12]['Out'],
                                              textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogOut(context,
                                                    snapshot.data!.docs[12]
                                                        .id);
                                              },),
                                          ),
                                          //S3
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(
                                              snapshot.data!.docs[13]['Out'],
                                              textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogOut(context,
                                                    snapshot.data!.docs[13]
                                                        .id);
                                              },),
                                          ),
                                          //S4
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(
                                              snapshot.data!.docs[14]['Out'],
                                              textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogOut(context,
                                                    snapshot.data!.docs[14]
                                                        .id);
                                              },),
                                          ),
                                          //S5
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(
                                              snapshot.data!.docs[15]['Out'],
                                              textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogOut(context,
                                                    snapshot.data!.docs[15]
                                                        .id);
                                              },),
                                          ),
                                          //S6
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(
                                              snapshot.data!.docs[16]['Out'],
                                              textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogOut(context,
                                                    snapshot.data!.docs[16]
                                                        .id);
                                              },),
                                          ),
                                          //S7
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(
                                              snapshot.data!.docs[17]['Out'],
                                              textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogOut(context,
                                                    snapshot.data!.docs[17]
                                                        .id);
                                              },),
                                          ),
                                          //S8
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(
                                              snapshot.data!.docs[18]['Out'],
                                              textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogOut(context,
                                                    snapshot.data!.docs[18]
                                                        .id);
                                              },),
                                          ),
                                          //S9
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(
                                              snapshot.data!.docs[19]['Out'],
                                              textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogOut(context,
                                                    snapshot.data!.docs[19]
                                                        .id);
                                              },),
                                          ),
                                          //S10
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(
                                              snapshot.data!.docs[11]['Out'],
                                              textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogOut(context,
                                                    snapshot.data!.docs[11]
                                                        .id);
                                              },),
                                          ),
                                        ],
                                      ),
//                                Text('인도자 : ${widget.name}'),
//                                IconButton(
//                                  icon: Icon(
//                                    Icons.edit,
//                                    color: Colors.grey[850],
//                                  ),
//                                  iconSize: 15,
//                                  onPressed: () {
////                                    modifyLeaderName(context);
////                                        .then((onValue){
////                                      leaderName = modifyLeaderName(context).toString();
////                                    }
////                                    );
//                                  },
//                                )
                                    ],
                                  ),
                                ],
                              ),
                            )),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }
      ),

      // Guitar
      StreamBuilder(
          stream: FirebaseFirestore.instance.collection('channels').snapshots(),
          builder: (context, snapshot) {
            if (snapshot == null || !snapshot.hasData) {
//              _icon = Icons.cancel;
//            setState(() {
//              _icon = Icons.cancel;
//            });
              return Container(
                child: Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.redAccent),
                  ),
                ),
              );
            }
//          _icon = Icons.check_circle;
            return Center(
              child: CupertinoScrollbar(
                child: SingleChildScrollView(
                  child: Container(
//                  width: MediaQuery.of(context).size.width * 0.9,
                    child: Column(
                      children: <Widget>[
                        Container(
                          margin: EdgeInsets.all(10),
                          child: Center(
                            child: Text(
                              'Guitar Category',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: (MediaQuery.of(context).size.width>1000)?30:15),
                            ),
                          ),
                        ),
                        Card(
                            child: Padding(
                              padding: const EdgeInsets.all(0.0),
                              child: Column(
                                children: <Widget>[
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment
                                        .spaceEvenly,
                                    children: <Widget>[
                                      Column(
                                        children: <Widget>[
                                          //E.G 1
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(
                                                snapshot.data!.docs[28]['name'],
                                            textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogName(
                                                    context,
                                                    snapshot.data!.docs[28]
                                                        .id);
                                              },),
                                          ),
                                          //E.G 2
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(
                                                snapshot.data!.docs[29]['name'],
                                            textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogName(
                                                    context,
                                                    snapshot.data!.docs[29]
                                                        .id);
                                              },),
                                          ),
                                          //A.G
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(
                                                snapshot.data!.docs[26]['name'],
                                            textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogName(
                                                    context,
                                                    snapshot.data!.docs[26]
                                                        .id);
                                              },),
                                          ),
                                          //Bass
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(
                                                snapshot.data!.docs[27]['name'],
                                            textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogName(
                                                    context,
                                                    snapshot.data!.docs[27]
                                                        .id);
                                              },),
                                          ),
                                          //spare_guitar_1
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(
                                                snapshot.data!.docs[52]['name'],
                                            textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogName(
                                                    context,
                                                    snapshot.data!.docs[52]
                                                        .id);
                                              },),
                                          ),
                                          //spare_guitar_2
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(
                                                snapshot.data!.docs[53]['name'],
                                            textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogName(
                                                    context,
                                                    snapshot.data!.docs[53]
                                                        .id);
                                              },),
                                          ),
                                        ],
                                      ),
                                      Column(
                                        children: <Widget>[
                                          //E.G 1
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(
                                                snapshot.data!.docs[2]['In'],
                                            textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogIn(context,
                                                    snapshot.data!.docs[2]
                                                        .id);
                                              },),
                                          ),
                                          //E.G 2
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(
                                                snapshot.data!.docs[3]['In'],
                                              textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogIn(context,
                                                    snapshot.data!.docs[3]
                                                        .id);
                                              },),
                                          ),
                                          //A.G
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(
                                                snapshot.data!.docs[0]['In'],
                                              textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogIn(context,
                                                    snapshot.data!.docs[0]
                                                        .id);
                                              },),
                                          ),
                                          //Bass
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(
                                                snapshot.data!.docs[1]['In'],
                                              textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogIn(context,
                                                    snapshot.data!.docs[1]
                                                        .id);
                                              },),
                                          ),
                                          //spare_guitar_1
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(
                                                snapshot.data!.docs[52]['In'],
                                              textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogIn(context,
                                                    snapshot.data!.docs[52]
                                                        .id);
                                              },),
                                          ),
                                          //spare_guitar_2
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(
                                                snapshot.data!.docs[53]['In'],
                                              textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogIn(context,
                                                    snapshot.data!.docs[53]
                                                        .id);
                                              },),
                                          ),
                                        ],
                                      ),
                                      Column(
                                        mainAxisSize: MainAxisSize
                                            .min,
                                        mainAxisAlignment: MainAxisAlignment
                                            .start,
                                        crossAxisAlignment: CrossAxisAlignment
                                            .start,
                                        children: <Widget>[
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(
                                                snapshot.data!.docs[2]['Out'],
                                              textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogOut(context,
                                                    snapshot.data!.docs[2]
                                                        .id);
                                              },),
                                          ),
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(
                                                snapshot.data!.docs[3]['Out'],
                                              textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogOut(context,
                                                    snapshot.data!.docs[3]
                                                        .id);
                                              },),
                                          ),
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(
                                                snapshot.data!.docs[0]['Out'],
                                              textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogOut(context,
                                                    snapshot.data!.docs[0]
                                                        .id);
                                              },),
                                          ),
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(
                                                snapshot.data!.docs[1]['Out'],
                                              textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogOut(context,
                                                    snapshot.data!.docs[1]
                                                        .id);
                                              },),
                                          ),
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(
                                                snapshot.data!.docs[52]['Out'],
                                              textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogOut(context,
                                                    snapshot.data!.docs[52]
                                                        .id);
                                              },),
                                          ),
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(
                                                snapshot.data!.docs[53]['Out'],
                                            textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogOut(context,
                                                    snapshot.data!.docs[53]
                                                        .id);
                                              },),
                                          ),
                                        ],
                                      ),
//                                Text('인도자 : ${widget.name}'),
//                                IconButton(
//                                  icon: Icon(
//                                    Icons.edit,
//                                    color: Colors.grey[850],
//                                  ),
//                                  iconSize: 15,
//                                  onPressed: () {
////                                    modifyLeaderName(context);
////                                        .then((onValue){
////                                      leaderName = modifyLeaderName(context).toString();
////                                    }
////                                    );
//                                  },
//                                )
                                    ],
                                  ),
                                ],
                              ),
                            )),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }
      ),

      // Keys
      StreamBuilder(
          stream: FirebaseFirestore.instance.collection('channels').snapshots(),
          builder: (context, snapshot) {
            if (snapshot == null || !snapshot.hasData) {
//              _icon = Icons.cancel;
//            setState(() {
//              _icon = Icons.cancel;
//            });
              return Container(
                child: Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.redAccent),
                  ),
                ),
              );
            }
//          _icon = Icons.check_circle;
            return Center(
              child: CupertinoScrollbar(
                child: SingleChildScrollView(
                  child: Container(
//                  width: MediaQuery.of(context).size.width * 0.9,
                    child: Column(
                      children: <Widget>[
                        Container(
                          margin: EdgeInsets.all(10),
                          child: Center(
                            child: Text(
                              'Keys Category',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: (MediaQuery.of(context).size.width>1000)?30:15),
                            ),
                          ),
                        ),
                        Card(
                            child: Padding(
                              padding: const EdgeInsets.all(0.0),
                              child: Column(
                                children: <Widget>[
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment
                                        .spaceEvenly,
                                    children: <Widget>[
                                      Column(
                                        children: <Widget>[
                                          //S90ES
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(snapshot.data!.docs[35]['name'],
                                            textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogName(context,
                                                    snapshot.data!.docs[35]
                                                        .id);
                                              },),
                                          ),
                                          //Motif
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(snapshot.data!.docs[32]['name'],
                                            textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogName(context,
                                                    snapshot.data!.docs[32]
                                                        .id);
                                              },),
                                          ),
                                          //Triton
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(snapshot.data!.docs[50]['name'],
                                            textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogName(context,
                                                    snapshot.data!.docs[50]
                                                        .id);
                                              },),
                                          ),
                                          //spare_key_1
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(snapshot.data!.docs[54]['name'],
                                            textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogName(context,
                                                    snapshot.data!.docs[54]
                                                        .id);
                                              },),
                                          ),
                                          //spare_key_2
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(snapshot.data!.docs[55]['name'],
                                            textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogName(context,
                                                    snapshot.data!.docs[55]
                                                        .id);
                                              },),
                                          ),
                                        ],
                                      ),
                                      Column(
                                        children: <Widget>[
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(
                                                snapshot.data!.docs[9]['In'],
                                            textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogIn(context,
                                                    snapshot.data!.docs[9]
                                                        .id);
                                              },),
                                          ),
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(
                                                snapshot.data!.docs[6]['In'],
                                            textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogIn(context,
                                                    snapshot.data!.docs[6]
                                                        .id);
                                              },),
                                          ),
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(
                                                snapshot.data!.docs[24]['In'],
                                            textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogIn(context,
                                                    snapshot.data!.docs[24]
                                                        .id);
                                              },),
                                          ),
                                          //spare_key_1
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(
                                                snapshot.data!.docs[54]['In'],
                                            textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogIn(context,
                                                    snapshot.data!.docs[54]
                                                        .id);
                                              },),
                                          ),
                                          //spare_key_2
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(
                                                snapshot.data!.docs[55]['In'],
                                              textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogIn(context,
                                                    snapshot.data!.docs[55]
                                                        .id);
                                              },),
                                          ),
                                        ],
                                      ),
                                      Column(
                                        mainAxisSize: MainAxisSize.min,
                                        mainAxisAlignment: MainAxisAlignment
                                            .start,
                                        crossAxisAlignment: CrossAxisAlignment
                                            .start,
                                        children: <Widget>[
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(
                                                snapshot.data!.docs[9]['Out'],
                                              textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogOut(context,
                                                    snapshot.data!.docs[9]
                                                        .id);
                                              },),
                                          ),
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(
                                                snapshot.data!.docs[6]['Out'],
                                              textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogOut(context,
                                                    snapshot.data!.docs[6]
                                                        .id);
                                              },),
                                          ),
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(
                                                snapshot.data!.docs[24]['Out'],
                                              textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogOut(context,
                                                    snapshot.data!.docs[24]
                                                        .id);
                                              },),
                                          ),
                                          //spare_key_1
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(
                                                snapshot.data!.docs[54]['Out'],
                                              textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogOut(context,
                                                    snapshot.data!.docs[54]
                                                        .id);
                                              },),
                                          ),
                                          //spare_key_2
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(
                                                snapshot.data!.docs[55]['Out'],
                                            textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogOut(context,
                                                    snapshot.data!.docs[55]
                                                        .id);
                                              },),
                                          ),
                                        ],
                                      ),
//                                Text('인도자 : ${widget.name}'),
//                                IconButton(
//                                  icon: Icon(
//                                    Icons.edit,
//                                    color: Colors.grey[850],
//                                  ),
//                                  iconSize: 15,
//                                  onPressed: () {
////                                    modifyLeaderName(context);
////                                        .then((onValue){
////                                      leaderName = modifyLeaderName(context).toString();
////                                    }
////                                    );
//                                  },
//                                )
                                    ],
                                  ),
                                ],
                              ),
                            )),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }
      ),

      // Drum
      StreamBuilder(
          stream: FirebaseFirestore.instance.collection('channels').snapshots(),
          builder: (context, snapshot) {
            if (snapshot == null || !snapshot.hasData) {
//              _icon = Icons.cancel;
//            setState(() {
//              _icon = Icons.cancel;
//            });
              return Container(
                child: Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.redAccent),
                  ),
                ),
              );
            }
//          _icon = Icons.check_circle;
            return Center(
              child: CupertinoScrollbar(
                child: SingleChildScrollView(
                  child: Container(
//                  width: MediaQuery.of(context).size.width * 0.9,
                    child: Column(
                      children: <Widget>[
                        Container(
                          margin: EdgeInsets.all(10),
                          child: Center(
                            child: Text(
                              'Drum Category',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: (MediaQuery.of(context).size.width>1000)?30:15),
                            ),
                          ),
                        ),
                        Card(
                            child: Padding(
                              padding: const EdgeInsets.all(0.0),
                              child: Column(
                                children: <Widget>[
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment
                                        .spaceEvenly,
                                    children: <Widget>[
                                      Column(
                                        children: <Widget>[
                                          //Kick
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(snapshot.data!.docs[31]['name'],
                                            textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogName(context,
                                                    snapshot.data!.docs[31]
                                                        .id);
                                              },),
                                          ),
                                          //Snare
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(snapshot.data!.docs[46]['name'],
                                            textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogName(context,
                                                    snapshot.data!.docs[46]
                                                        .id);
                                              },),
                                          ),
                                          //Hi-Hat
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(snapshot.data!.docs[30]['name'],
                                            textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogName(context,
                                                    snapshot.data!.docs[30]
                                                        .id);
                                              },),
                                          ),
                                          //Tom1
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(snapshot.data!.docs[47]['name'],
                                            textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogName(context,
                                                    snapshot.data!.docs[47]
                                                        .id);
                                              },),
                                          ),
                                          //Tom2
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(snapshot.data!.docs[48]['name'],
                                            textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogName(context,
                                                    snapshot.data!.docs[48]
                                                        .id);
                                              },),
                                          ),
                                          //Tom3
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(snapshot.data!.docs[49]['name'],
                                            textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogName(context,
                                                    snapshot.data!.docs[49]
                                                        .id);
                                              },),
                                          ),
                                          //OH L
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(snapshot.data!.docs[33]['name'],
                                            textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogName(context,
                                                    snapshot.data!.docs[33]
                                                        .id);
                                              },),
                                          ),
                                          //OH R
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(snapshot.data!.docs[34]['name'],
                                            textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogName(context,
                                                    snapshot.data!.docs[34]
                                                        .id);
                                              },),
                                          ),
                                          //spare_drum_1
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(snapshot.data!.docs[56]['name'],
                                            textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogName(context,
                                                    snapshot.data!.docs[56]
                                                        .id);
                                              },),
                                          ),
                                          //spare_drum_2
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(snapshot.data!.docs[57]['name'],
                                            textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogName(context,
                                                    snapshot.data!.docs[57]
                                                        .id);
                                              },),
                                          ),
                                        ],
                                      ),
                                      Column(
                                        children: <Widget>[
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(
                                                snapshot.data!.docs[5]['In'],
                                            textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogIn(context,
                                                    snapshot.data!.docs[5]
                                                        .id);
                                              },),
                                          ),
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(
                                                snapshot.data!.docs[20]['In'],
                                            textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogIn(context,
                                                    snapshot.data!.docs[20]
                                                        .id);
                                              },),
                                          ),
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(
                                                snapshot.data!.docs[4]['In'],
                                              textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogIn(context,
                                                    snapshot.data!.docs[4]
                                                        .id);
                                              },),
                                          ),
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(
                                                snapshot.data!.docs[21]['In'],
                                              textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogIn(context,
                                                    snapshot.data!.docs[21]
                                                        .id);
                                              },),
                                          ),
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(
                                                snapshot.data!.docs[22]['In'],
                                              textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogIn(context,
                                                    snapshot.data!.docs[22]
                                                        .id);
                                              },),
                                          ),
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(
                                                snapshot.data!.docs[23]['In'],
                                              textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogIn(context,
                                                    snapshot.data!.docs[23]
                                                        .id);
                                              },),
                                          ),
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(
                                                snapshot.data!.docs[7]['In'],
                                              textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogIn(context,
                                                    snapshot.data!.docs[7]
                                                        .id);
                                              },),
                                          ),
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(
                                                snapshot.data!.docs[8]['In'],
                                              textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogIn(context,
                                                    snapshot.data!.docs[8]
                                                        .id);
                                              },),
                                          ),
                                          //spare_drum_1
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(
                                                snapshot.data!.docs[56]['In'],
                                              textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogIn(context,
                                                    snapshot.data!.docs[56]
                                                        .id);
                                              },),
                                          ),
                                          //spare_drum_2
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(
                                                snapshot.data!.docs[57]['In'],
                                              textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogIn(context,
                                                    snapshot.data!.docs[57]
                                                        .id);
                                              },),
                                          ),
                                        ],
                                      ),
                                      Column(
                                        mainAxisSize: MainAxisSize.min,
                                        mainAxisAlignment: MainAxisAlignment
                                            .start,
                                        crossAxisAlignment: CrossAxisAlignment
                                            .start,
                                        children: <Widget>[
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(
                                                snapshot.data!.docs[5]['Out'],
                                              textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogOut(context,
                                                    snapshot.data!.docs[5]
                                                        .id);
                                              },),
                                          ),
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(
                                                snapshot.data!.docs[20]['Out'],
                                              textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogOut(context,
                                                    snapshot.data!.docs[20]
                                                        .id);
                                              },),
                                          ),
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(
                                                snapshot.data!.docs[4]['Out'],
                                            textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogOut(context,
                                                    snapshot.data!.docs[4]
                                                        .id);
                                              },),
                                          ),
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(
                                                snapshot.data!.docs[21]['Out'],
                                            textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogOut(context,
                                                    snapshot.data!.docs[21]
                                                        .id);
                                              },),
                                          ),
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(
                                                snapshot.data!.docs[22]['Out'],
                                            textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogOut(context,
                                                    snapshot.data!.docs[22]
                                                        .id);
                                              },),
                                          ),
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(
                                                snapshot.data!.docs[23]['Out'],
                                            textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogOut(context,
                                                    snapshot.data!.docs[23]
                                                        .id);
                                              },),
                                          ),
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(
                                                snapshot.data!.docs[7]['Out'],
                                            textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogOut(context,
                                                    snapshot.data!.docs[7]
                                                        .id);
                                              },),
                                          ),
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(
                                                snapshot.data!.docs[8]['Out'],
                                            textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogOut(context,
                                                    snapshot.data!.docs[8]
                                                        .id);
                                              },),
                                          ),
                                          //spare_drum_1
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(
                                                snapshot.data!.docs[56]['Out'],
                                            textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogOut(context,
                                                    snapshot.data!.docs[56]
                                                        .id);
                                              },),
                                          ),
                                          //spare_drum_2
                                          Container(
                                            width: size.width * 0.25,
                                            child: FlatButton(child: Text(
                                                snapshot.data!.docs[57]['Out'],
                                            textScaleFactor: (MediaQuery.of(context).size.width>1000)?2:0.9,),
                                              onPressed: () {
                                                updateDialogOut(context,
                                                    snapshot.data!.docs[57]
                                                        .id);
                                              },),
                                          ),
                                        ],
                                      ),
//                                Text('인도자 : ${widget.name}'),
//                                IconButton(
//                                  icon: Icon(
//                                    Icons.edit,
//                                    color: Colors.grey[850],
//                                  ),
//                                  iconSize: 15,
//                                  onPressed: () {
////                                    modifyLeaderName(context);
////                                        .then((onValue){
////                                      leaderName = modifyLeaderName(context).toString();
////                                    }
////                                    );
//                                  },
//                                )
                                    ],
                                  ),
                                ],
                              ),
                            )),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }
      ),

//      // 16Ch
//      StreamBuilder(
//          stream: FirebaseFirestore.instance.collection('channels').snapshots(),
//          builder: (context, snapshot) {
//            if (snapshot == null || !snapshot.hasData) {
////              _icon = Icons.cancel;
////            setState(() {
////              _icon = Icons.cancel;
////            });
//              return Container(
//                child: Center(
//                  child: CircularProgressIndicator(
//                    valueColor: AlwaysStoppedAnimation<Color>(Colors.redAccent),
//                  ),
//                ),
//              );
//            }
////          _icon = Icons.check_circle;
//            return GridView.count(
//              crossAxisCount: 3,
//              crossAxisSpacing: 30,
//              children: <Widget>[
//                FlatButton(child: Text('16채널'), onPressed: () {},),
//                FlatButton(child: Text('In'), onPressed: () {
//                  List temp = [];
//                  for (int i = 0; i < 15; i++) {
//                    dynamic _temp = snapshot.data!.docs[i]['in'].split(
//                        "채널 ");
//                    temp.add(_temp);
//                    print('${snapshot.data!.docs[i]['name']} : ${temp[i]}');
////                    if (i == 24){
////                      print(snapshot.data!.docs[i]['In']+' : '+ temp.toString());
////                    }
//                  }
//                },),
//                FlatButton(child: Text('Monitor'), onPressed: () {
//                  for (int i = 0; i < 15; i++) {
//                    print(snapshot.data!.docs[i]['out'].split("채널 "));
//                  }
//                },),
//                FlatButton(child: Text('1번'),),
//                FlatButton(child: Text(snapshot.data!.docs[0]['inName']), onPressed: (){updateDialogIn(context, snapshot.data!.docs[0].id);},),
//                FlatButton(child: Text(snapshot.data!.docs[0]['outName']),
//                  onPressed: () {
//                    updateDialogOut(
//                        context, snapshot.data!.docs[0].id);
//                  },),
//                FlatButton(child: Text('2번'),),
//                FlatButton(child: Text(snapshot.data!.docs[1]['inName']), onPressed: (){updateDialogIn(context, snapshot.data!.docs[1].id);},),
//                FlatButton(child: Text(snapshot.data!.docs[1]['outName']),
//                  onPressed: () {
//                    updateDialogOut(
//                        context, snapshot.data!.docs[1].id);
//                  },),
//                FlatButton(child: Text('3번'),),
//                FlatButton(child: Text(snapshot.data!.docs[2]['inName']), onPressed: (){updateDialogIn(context, snapshot.data!.docs[2].id);},),
//                FlatButton(child: Text(snapshot.data!.docs[2]['outName']), onPressed: (){updateDialogOut(context, snapshot.data!.docs[2].id);},),
//                FlatButton(child: Text('4번'),),
//                FlatButton(child: Text(snapshot.data!.docs[3]['inName']), onPressed: (){updateDialogIn(context, snapshot.data!.docs[3].id);},),
//                FlatButton(child: Text(snapshot.data!.docs[3]['outName']), onPressed: (){updateDialogOut(context, snapshot.data!.docs[3].id);},),
//                FlatButton(child: Text('5번'),),
//                FlatButton(child: Text(snapshot.data!.docs[4]['inName']), onPressed: (){updateDialogIn(context, snapshot.data!.docs[4].id);},),
//                FlatButton(child: Text(snapshot.data!.docs[4]['outName']), onPressed: (){updateDialogOut(context, snapshot.data!.docs[4].id);},),
//                FlatButton(child: Text('6번'),),
//                FlatButton(child: Text(snapshot.data!.docs[5]['in']),),
//                FlatButton(child: Text(snapshot.data!.docs[5]['out']),),
//                FlatButton(child: Text('7번'),),
//                FlatButton(child: Text(snapshot.data!.docs[6]['in']),),
//                FlatButton(child: Text(snapshot.data!.docs[6]['out']),),
//                FlatButton(child: Text('8번'),),
//                FlatButton(child: Text(snapshot.data!.docs[7]['in']),),
//                FlatButton(child: Text(snapshot.data!.docs[7]['out']),),
//                FlatButton(child: Text('9번'),),
//                FlatButton(child: Text(snapshot.data!.docs[8]['in']),),
//                FlatButton(child: Text(snapshot.data!.docs[8]['out']),),
//                FlatButton(child: Text('10번'),),
//                FlatButton(child: Text(snapshot.data!.docs[9]['in']),),
//                FlatButton(child: Text(snapshot.data!.docs[9]['out']),),
//                FlatButton(child: Text('11번'),),
//                FlatButton(child: Text(snapshot.data!.docs[10]['in']),),
//                FlatButton(child: Text(snapshot.data!.docs[10]['out']),),
//                FlatButton(child: Text('12번'),),
//                FlatButton(child: Text(snapshot.data!.docs[11]['in']),),
//                FlatButton(child: Text(snapshot.data!.docs[11]['out']),),
//                FlatButton(child: Text('13번'),),
//                FlatButton(child: Text(snapshot.data!.docs[12]['in']),),
//                FlatButton(child: Text(snapshot.data!.docs[12]['out']),),
//                FlatButton(child: Text('14번'),),
//                FlatButton(child: Text(snapshot.data!.docs[13]['in']),),
//                FlatButton(child: Text(snapshot.data!.docs[13]['out']),),
//                FlatButton(child: Text('15번'),),
//                FlatButton(child: Text(snapshot.data!.docs[14]['in']),),
//                FlatButton(child: Text(snapshot.data!.docs[14]['out']),),
//                FlatButton(child: Text('16번'),),
//                FlatButton(child: Text(snapshot.data!.docs[15]['in']),),
//                FlatButton(child: Text(snapshot.data!.docs[15]['out']),),
//              ],
//            );
//          }
//      ),

    ];


    return Scaffold(
        backgroundColor: Colors.amber[200],
        resizeToAvoidBottomInset: false,
        
        extendBodyBehindAppBar: false,
        bottomNavigationBar: BottomNavigationBar(
          backgroundColor: Colors.amber,
            onTap: _onItemTapped,
            currentIndex: _selectedIndex,
            type: BottomNavigationBarType.shifting,
            unselectedItemColor: Colors.black,
            selectedItemColor: Colors.black,
//          onTap: _onItemTapped,
//          currentIndex: _selectedIndex,
            items: <BottomNavigationBarItem>[
              BottomNavigationBarItem(icon: Image.asset(
                'assets/icons/leader.png', width: 33,
                height: 33,
                color: Colors.grey[850],), label: 'Singer',),
              BottomNavigationBarItem(icon: Image.asset(
                'assets/icons/eg1.png', width: 33,
                height: 33,
                color: Colors.grey[850],), label: 'Guitar',),
              BottomNavigationBarItem(icon: Image.asset(
                'assets/icons/s90es.png', width: 33,
                height: 33,
                color: Colors.grey[850],), label: 'Keys',),
              BottomNavigationBarItem(icon: Image.asset(
                'assets/icons/snare.png', width: 33,
                height: 33,
                color: Colors.grey[850],), label: 'Drum',),
//              BottomNavigationBarItem(icon: Text('16Ch'), title: Text('16ch'),),

            ]),
        appBar: AppBar(
          leading: IconButton(icon: FaIcon(FontAwesomeIcons.powerOff), onPressed: (){
            _confirmLogout(context);
          },),
          title: Text('채널 수정하기'),
//          actions: <Widget>[
////            Icon(_icon),
//            IconButton(icon: Icon(Icons.help, color: Colors.grey[850],),
//              onPressed: () {
//                crudObj.getData().then((results) {
//                  setState(() {
////                crudObj = results;
//                  Navigator.push(context, MaterialPageRoute(builder: (context) => HelpForModCh()));
//                  });
//                });
//              },),
//            SizedBox(width: 10,),
//          ],
        ),
        body: IndexedStack(
          index: _selectedIndex,
          children: _selectedNavigationBarWidget,
//              child: Row(
//                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                children: <Widget>[
////                  Column(
////                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
////                    crossAxisAlignment: CrossAxisAlignment.center,
////                    children: <Widget>[
////                      FlatButton(child: Text('0')),
////                      FlatButton(child: Text('1')),
////                      FlatButton(child: Text('2')),
////                      FlatButton(child: Text('3')),
////                      FlatButton(child: Text('4')),
////                      FlatButton(child: Text('5')),
////                      FlatButton(child: Text('6')),
////                      FlatButton(child: Text('7')),
////                      FlatButton(child: Text('8')),
////                      FlatButton(child: Text('9')),
////                      FlatButton(child: Text('10')),
////                      FlatButton(child: Text('11')),
////                      FlatButton(child: Text('12')),
////                      FlatButton(child: Text('13')),
////                      FlatButton(child: Text('14')),
////                      FlatButton(child: Text('15')),
////                      FlatButton(child: Text('16')),
////                      FlatButton(child: Text('17')),
////                      FlatButton(child: Text('18')),
////                      FlatButton(child: Text('19')),
////                      FlatButton(child: Text('20')),
////                      FlatButton(child: Text('21')),
////                      FlatButton(child: Text('22')),
////                      FlatButton(child: Text('23')),
////                      FlatButton(child: Text('24')),
////                      FlatButton(child: Text('25')),
////                    ],
////                  ),
//                  Column(
//                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                    children: <Widget>[
//                      Text('CHANNEL'),

//                      //A.G
//                      FlatButton(child: Text(snapshot.data!.docs[26]['name']), onPressed: (){updateDialogName(context, snapshot.data!.docs[26].id);},),
//                      //Bass
//                      FlatButton(child: Text(snapshot.data!.docs[27]['name']), onPressed: (){updateDialogName(context, snapshot.data!.docs[27].id);},),
//                      //E.G 1
//                      FlatButton(child: Text(snapshot.data!.docs[28]['name']), onPressed: (){updateDialogName(context, snapshot.data!.docs[28].id);},),
//                      //E.G 2
//                      FlatButton(child: Text(snapshot.data!.docs[29]['name']), onPressed: (){updateDialogName(context, snapshot.data!.docs[29].id);},),
//                      //Hi-Hat
//                      FlatButton(child: Text(snapshot.data!.docs[30]['name']), onPressed: (){updateDialogName(context, snapshot.data!.docs[30].id);},),
//                      //Kick
//                      FlatButton(child: Text(snapshot.data!.docs[31]['name']), onPressed: (){updateDialogName(context, snapshot.data!.docs[31].id);},),
//                      //Motif
//                      FlatButton(child: Text(snapshot.data!.docs[32]['name']), onPressed: (){updateDialogName(context, snapshot.data!.docs[32].id);},),
//                      //OH L
//                      FlatButton(child: Text(snapshot.data!.docs[33]['name']), onPressed: (){updateDialogName(context, snapshot.data!.docs[33].id);},),
//                      //OH R
//                      FlatButton(child: Text(snapshot.data!.docs[34]['name']), onPressed: (){updateDialogName(context, snapshot.data!.docs[34].id);},),
//                      //S90ES
//                      FlatButton(child: Text(snapshot.data!.docs[35]['name']), onPressed: (){updateDialogName(context, snapshot.data!.docs[35].id);},),
//                      //S1
//                      FlatButton(child: Text(snapshot.data!.docs[36]['name']), onPressed: (){updateDialogName(context, snapshot.data!.docs[36].id);},),
//                      //S10
//                      FlatButton(child: Text(snapshot.data!.docs[37]['name']), onPressed: (){updateDialogName(context, snapshot.data!.docs[37].id);},),
//                      //S2
//                      FlatButton(child: Text(snapshot.data!.docs[38]['name']), onPressed: (){updateDialogName(context, snapshot.data!.docs[38].id);},),
//                      //S3
//                      FlatButton(child: Text(snapshot.data!.docs[39]['name']), onPressed: (){updateDialogName(context, snapshot.data!.docs[39].id);},),
//                      //S4
//                      FlatButton(child: Text(snapshot.data!.docs[40]['name']), onPressed: (){updateDialogName(context, snapshot.data!.docs[40].id);},),
//                      //S5
//                      FlatButton(child: Text(snapshot.data!.docs[41]['name']), onPressed: (){updateDialogName(context, snapshot.data!.docs[41].id);},),
//                      //S6
//                      FlatButton(child: Text(snapshot.data!.docs[42]['name']), onPressed: (){updateDialogName(context, snapshot.data!.docs[42].id);},),
//                      //S7
//                      FlatButton(child: Text(snapshot.data!.docs[43]['name']), onPressed: (){updateDialogName(context, snapshot.data!.docs[43].id);},),
//                      //S8
//                      FlatButton(child: Text(snapshot.data!.docs[44]['name']), onPressed: (){updateDialogName(context, snapshot.data!.docs[44].id);},),
//                      //S9
//                      FlatButton(child: Text(snapshot.data!.docs[45]['name']), onPressed: (){updateDialogName(context, snapshot.data!.docs[45].id);},),
//                      //Snare
//                      FlatButton(child: Text(snapshot.data!.docs[46]['name']), onPressed: (){updateDialogName(context, snapshot.data!.docs[46].id);},),
//                      //Tom1
//                      FlatButton(child: Text(snapshot.data!.docs[47]['name']), onPressed: (){updateDialogName(context, snapshot.data!.docs[47].id);},),
//                      //Tom2
//                      FlatButton(child: Text(snapshot.data!.docs[48]['name']), onPressed: (){updateDialogName(context, snapshot.data!.docs[48].id);},),
//                      //Tom3
//                      FlatButton(child: Text(snapshot.data!.docs[49]['name']), onPressed: (){updateDialogName(context, snapshot.data!.docs[49].id);},),
//                      //Triton
//                      FlatButton(child: Text(snapshot.data!.docs[50]['name']), onPressed: (){updateDialogName(context, snapshot.data!.docs[50].id);},),
//                      //Leader
//                      FlatButton(child: Text(snapshot.data!.docs[51]['name']), onPressed: (){updateDialogName(context, snapshot.data!.docs[51].id);},),
//                    ],
//                  ),
//                  Column(
//                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                    children: <Widget>[
//                      Text('INPUT'),
//                      //A.G
//                      FlatButton(child: Text(snapshot.data!.docs[0]['In']), onPressed: (){updateDialogIn(context, snapshot.data!.docs[0].id);},),
//                      //Bass
//                      FlatButton(child: Text(snapshot.data!.docs[1]['In']), onPressed: (){updateDialogIn(context, snapshot.data!.docs[1].id);},),
//                      //E.G 1
//                      FlatButton(child: Text(snapshot.data!.docs[2]['In']), onPressed: (){updateDialogIn(context, snapshot.data!.docs[2].id);},),
//                      //E.G 2
//                      FlatButton(child: Text(snapshot.data!.docs[3]['In']), onPressed: (){updateDialogIn(context, snapshot.data!.docs[3].id);},),
//                      //Hi-Hat
//                      FlatButton(child: Text(snapshot.data!.docs[4]['In']), onPressed: (){updateDialogIn(context, snapshot.data!.docs[4].id);},),
//                      //Kick
//                      FlatButton(child: Text(snapshot.data!.docs[5]['In']), onPressed: (){updateDialogIn(context, snapshot.data!.docs[5].id);},),
//                      //Motif
//                      FlatButton(child: Text(snapshot.data!.docs[6]['In']), onPressed: (){updateDialogIn(context, snapshot.data!.docs[6].id);},),
//                      //OH L
//                      FlatButton(child: Text(snapshot.data!.docs[7]['In']), onPressed: (){updateDialogIn(context, snapshot.data!.docs[7].id);},),
//                      //OH R
//                      FlatButton(child: Text(snapshot.data!.docs[8]['In']), onPressed: (){updateDialogIn(context, snapshot.data!.docs[8].id);},),
//                      //S90ES
//                      FlatButton(child: Text(snapshot.data!.docs[9]['In']), onPressed: (){updateDialogIn(context, snapshot.data!.docs[9].id);},),
//                      //S1
//                      FlatButton(child: Text(snapshot.data!.docs[10]['In']), onPressed: (){updateDialogIn(context, snapshot.data!.docs[10].id);},),
//                      //S10
//                      FlatButton(child: Text(snapshot.data!.docs[11]['In']), onPressed: (){updateDialogIn(context, snapshot.data!.docs[11].id);},),
//                      //S2
//                      FlatButton(child: Text(snapshot.data!.docs[12]['In']), onPressed: (){updateDialogIn(context, snapshot.data!.docs[12].id);},),
//                      //S3
//                      FlatButton(child: Text(snapshot.data!.docs[13]['In']), onPressed: (){updateDialogIn(context, snapshot.data!.docs[13].id);},),
//                      //S4
//                      FlatButton(child: Text(snapshot.data!.docs[14]['In']), onPressed: (){updateDialogIn(context, snapshot.data!.docs[14].id);},),
//                      //S5
//                      FlatButton(child: Text(snapshot.data!.docs[15]['In']), onPressed: (){updateDialogIn(context, snapshot.data!.docs[15].id);},),
//                      //S6
//                      FlatButton(child: Text(snapshot.data!.docs[16]['In']), onPressed: (){updateDialogIn(context, snapshot.data!.docs[16].id);},),
//                      //S7
//                      FlatButton(child: Text(snapshot.data!.docs[17]['In']), onPressed: (){updateDialogIn(context, snapshot.data!.docs[17].id);},),
//                      //S8
//                      FlatButton(child: Text(snapshot.data!.docs[18]['In']), onPressed: (){updateDialogIn(context, snapshot.data!.docs[18].id);},),
//                      //S9
//                      FlatButton(child: Text(snapshot.data!.docs[19]['In']), onPressed: (){updateDialogIn(context, snapshot.data!.docs[19].id);},),
//                      //Snare
//                      FlatButton(child: Text(snapshot.data!.docs[20]['In']), onPressed: (){updateDialogIn(context, snapshot.data!.docs[20].id);},),
//                      //Tom1
//                      FlatButton(child: Text(snapshot.data!.docs[21]['In']), onPressed: (){updateDialogIn(context, snapshot.data!.docs[21].id);},),
//                      //Tom2
//                      FlatButton(child: Text(snapshot.data!.docs[22]['In']), onPressed: (){updateDialogIn(context, snapshot.data!.docs[22].id);},),
//                      //Tom3
//                      FlatButton(child: Text(snapshot.data!.docs[23]['In']), onPressed: (){updateDialogIn(context, snapshot.data!.docs[23].id);},),
//                      //Triton
//                      FlatButton(child: Text(snapshot.data!.docs[24]['In']), onPressed: (){updateDialogIn(context, snapshot.data!.docs[24].id);},),
//                      //Leader
//                      FlatButton(child: Text(snapshot.data!.docs[25]['In']), onPressed: (){updateDialogIn(context, snapshot.data!.docs[25].id);},),
//                    ],
//                  ),
//                  Column(
//                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                    children: <Widget>[
//                      Text('MONITOR'),
//                      FlatButton(child: Text(snapshot.data!.docs[0]['Out']), onPressed: (){updateDialogOut(context, snapshot.data!.docs[0].id);},),
//                      FlatButton(child: Text(snapshot.data!.docs[1]['Out']), onPressed: (){updateDialogOut(context, snapshot.data!.docs[1].id);},),
//                      FlatButton(child: Text(snapshot.data!.docs[2]['Out']), onPressed: (){updateDialogOut(context, snapshot.data!.docs[2].id);},),
//                      FlatButton(child: Text(snapshot.data!.docs[3]['Out']), onPressed: (){updateDialogOut(context, snapshot.data!.docs[3].id);},),
//                      FlatButton(child: Text(snapshot.data!.docs[4]['Out']), onPressed: (){updateDialogOut(context, snapshot.data!.docs[4].id);},),
//                      FlatButton(child: Text(snapshot.data!.docs[5]['Out']), onPressed: (){updateDialogOut(context, snapshot.data!.docs[5].id);},),
//                      FlatButton(child: Text(snapshot.data!.docs[6]['Out']), onPressed: (){updateDialogOut(context, snapshot.data!.docs[6].id);},),
//                      FlatButton(child: Text(snapshot.data!.docs[7]['Out']), onPressed: (){updateDialogOut(context, snapshot.data!.docs[7].id);},),
//                      FlatButton(child: Text(snapshot.data!.docs[8]['Out']), onPressed: (){updateDialogOut(context, snapshot.data!.docs[8].id);},),
//                      FlatButton(child: Text(snapshot.data!.docs[9]['Out']), onPressed: (){updateDialogOut(context, snapshot.data!.docs[9].id);},),
//                      FlatButton(child: Text(snapshot.data!.docs[10]['Out']), onPressed: (){updateDialogOut(context, snapshot.data!.docs[10].id);},),
//                      FlatButton(child: Text(snapshot.data!.docs[11]['Out']), onPressed: (){updateDialogOut(context, snapshot.data!.docs[11].id);},),
//                      FlatButton(child: Text(snapshot.data!.docs[12]['Out']), onPressed: (){updateDialogOut(context, snapshot.data!.docs[12].id);},),
//                      FlatButton(child: Text(snapshot.data!.docs[13]['Out']), onPressed: (){updateDialogOut(context, snapshot.data!.docs[13].id);},),
//                      FlatButton(child: Text(snapshot.data!.docs[14]['Out']), onPressed: (){updateDialogOut(context, snapshot.data!.docs[14].id);},),
//                      FlatButton(child: Text(snapshot.data!.docs[15]['Out']), onPressed: (){updateDialogOut(context, snapshot.data!.docs[15].id);},),
//                      FlatButton(child: Text(snapshot.data!.docs[16]['Out']), onPressed: (){updateDialogOut(context, snapshot.data!.docs[16].id);},),
//                      FlatButton(child: Text(snapshot.data!.docs[17]['Out']), onPressed: (){updateDialogOut(context, snapshot.data!.docs[17].id);},),
//                      FlatButton(child: Text(snapshot.data!.docs[18]['Out']), onPressed: (){updateDialogOut(context, snapshot.data!.docs[18].id);},),
//                      FlatButton(child: Text(snapshot.data!.docs[19]['Out']), onPressed: (){updateDialogOut(context, snapshot.data!.docs[19].id);},),
//                      FlatButton(child: Text(snapshot.data!.docs[20]['Out']), onPressed: (){updateDialogOut(context, snapshot.data!.docs[20].id);},),
//                      FlatButton(child: Text(snapshot.data!.docs[21]['Out']), onPressed: (){updateDialogOut(context, snapshot.data!.docs[21].id);},),
//                      FlatButton(child: Text(snapshot.data!.docs[22]['Out']), onPressed: (){updateDialogOut(context, snapshot.data!.docs[22].id);},),
//                      FlatButton(child: Text(snapshot.data!.docs[23]['Out']), onPressed: (){updateDialogOut(context, snapshot.data!.docs[23].id);},),
//                      FlatButton(child: Text(snapshot.data!.docs[24]['Out']), onPressed: (){updateDialogOut(context, snapshot.data!.docs[24].id);},),
//                      FlatButton(child: Text(snapshot.data!.docs[25]['Out']), onPressed: (){updateDialogOut(context, snapshot.data!.docs[25].id);},),
//                    ],
//                  ),
//                ],
//              ),
        ));
  }

  Future<Null> _confirmLogout (BuildContext context) async {
    await showDialog(
      context: context,
      builder: (BuildContext context) {
        return ConfirmLogOut();
      },
    );
  }
}

