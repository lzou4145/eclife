import 'package:eclife/common/app_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class EnhancedVerificationCodeInput extends StatefulWidget {
  final int codeLength;
  final double boxSize;
  final double spacing;
  final ValueChanged<String>? onCompleted;

  const EnhancedVerificationCodeInput({
    super.key,
    this.codeLength = 6,
    this.boxSize = 50,
    this.spacing = 8,
    this.onCompleted,
  });

  @override
  _EnhancedVerificationCodeInputState createState() =>
      _EnhancedVerificationCodeInputState();
}

class _EnhancedVerificationCodeInputState
    extends State<EnhancedVerificationCodeInput> {
  late List<TextEditingController> _controllers;
  late List<FocusNode> _focusNodes;
  late List<String> _codes;
  final GlobalKey _pasteKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(
      widget.codeLength,
      (index) => TextEditingController(),
    );

    _focusNodes = List.generate(widget.codeLength, (index) => FocusNode());

    _codes = List.filled(widget.codeLength, '');
  }

  @override
  void dispose() {
    for (var controller in _controllers) {
      controller.dispose();
    }
    for (var node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  void _onChanged(String value, int index) {
    setState(() {
      _codes[index] = value;
    });

    // 自动跳转
    if (value.isNotEmpty && index < widget.codeLength - 1) {
      FocusScope.of(context).requestFocus(_focusNodes[index + 1]);
    }
    // 删除当前字符后回退到上一个输入框（第一个不处理）
    else if (value.isEmpty && index > 0) {
      FocusScope.of(context).requestFocus(_focusNodes[index - 1]);
    }

    if (index == widget.codeLength - 1) {
      _checkCompletion();
    }
  }

  void _onBackPressed(int index) {
    if (_codes[index].isEmpty && index > 0) {
      FocusScope.of(context).requestFocus(_focusNodes[index - 1]);
    }
  }

  void _checkCompletion() {
    if (_codes.every((code) => code.isNotEmpty)) {
      widget.onCompleted?.call(_codes.join());
    }
  }

  // 粘贴验证码
  void _pasteCode(String code) {
    List<String> digits = code.replaceAll(RegExp(r'\D'), '').split('');

    for (int i = 0; i < digits.length && i < widget.codeLength; i++) {
      _controllers[i].text = digits[i];
      _codes[i] = digits[i];
    }

    _checkCompletion();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(widget.codeLength, (index) {
            return Container(
              width: widget.boxSize,
              height: widget.boxSize,
              // margin: EdgeInsets.symmetric(horizontal: widget.spacing / 2),
              child: TextField(
                controller: _controllers[index],
                focusNode: _focusNodes[index],
                textAlign: TextAlign.center,
                keyboardType: TextInputType.number,
                maxLength: 1,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                decoration: InputDecoration(
                  contentPadding: EdgeInsets.zero, // 去掉内边距
                  // isDense: true,
                  counterText: '',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(
                      color: AppColor.colorCCC, // 这里会生效
                      width: 1,
                    ),
                  ),
                ),
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                onChanged: (value) => _onChanged(value, index),
              ),
            );
          }),
        ),
        // SizedBox(height: 16),

        // // 粘贴按钮
        // TextButton.icon(
        //   onPressed: () async {
        //     final data = await Clipboard.getData('text/plain');
        //     if (data?.text != null) {
        //       _pasteCode(data!.text!);
        //     }
        //   },
        //   icon: Icon(Icons.paste),
        //   label: Text('粘贴验证码'),
        // ),
      ],
    );
  }
}
