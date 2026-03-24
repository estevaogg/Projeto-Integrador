import 'package:flutter/material.dart';

class IFPR extends StatefulWidget {
  @override
  State<StatefulWidget> createState() {
    return _IfprState();
  }
}

class _IfprState extends State<IFPR> {
  final _ifprController = PageController();
  int _page = 0;

  final List<Widget> _listapaginas = [
    Text('page 1'),
    Text('page 2'),
    Text('page 3'),
  ];

  void _changeStep(bool nextPage) {
    if (nextPage) {
      if (_page < _listapaginas.length - 1) {
        setState(() => _page++);
        _ifprController.nextPage(
          duration: Duration(milliseconds: 300),
          curve: Curves.easeIn,
        );
      }
    } else if (_page > 0 && !nextPage) {
      setState(() => _page--);
      _ifprController.previousPage(
        duration: Duration(milliseconds: 300),
        curve: Curves.easeIn,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('IFPR')),
      body: PageView.builder(
        controller: _ifprController,
        itemCount: _listapaginas.length,
        itemBuilder: (context, index) {
          return _listapaginas[index];
        },
      ),
      bottomNavigationBar: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          TextButton(
            onPressed: () => _changeStep(false),
            child: Text("Anterior"),
          ),
          TextButton(
            onPressed: () => _changeStep(true),
            child: Text("Próximo"),
          ),
        ],
      ),
    );
  }
}
