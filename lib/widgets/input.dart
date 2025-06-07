import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_keyboard_visibility/flutter_keyboard_visibility.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/values.dart';

class InputWidget extends ConsumerStatefulWidget {
  /// NOTE: inputProvider should be watched before passed to InputWidget
  final InputProvider inputProvider;

  /// reset the state of inputProvider when resetProvider changes
  final StringValueProvider? resetProvider;

  /// the initial text in TextFormField
  final String initialText;

  /// update the state of inputProvider when text changes
  final bool updateProviderOnChanged;

  /// scroll the text to the end when init
  final bool scrollToEndOnInit;

  // the following arguments will be passed to TextFormField directly
  final bool isDense;
  final bool readOnly;
  final Widget? prefixIcon;
  final BoxConstraints? prefixIconConstraints;
  final Widget? suffixIcon;
  final BoxConstraints? suffixIconConstraints;
  final String? hintText;
  final Widget? error;
  final String? errorText;
  final Color? fillColor;
  final Color? cursorColor;
  final EdgeInsets? contentPadding;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputType? keyboardType;
  final bool obscureText;
  final AutovalidateMode? autovalidateMode;
  final String? Function(String?)? validator;

  const InputWidget({
    super.key,
    required this.inputProvider,
    this.resetProvider,
    this.initialText = '',
    this.updateProviderOnChanged = false,
    this.scrollToEndOnInit = false,
    this.isDense = false,
    this.readOnly = false,
    this.prefixIcon,
    this.prefixIconConstraints,
    this.suffixIcon,
    this.suffixIconConstraints,
    this.hintText,
    this.error,
    this.errorText,
    this.fillColor,
    this.cursorColor,
    this.contentPadding,
    this.inputFormatters,
    this.keyboardType,
    this.obscureText = false,
    this.autovalidateMode,
    this.validator,
  });

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _InputWidgetState();
}

class _InputWidgetState extends ConsumerState<InputWidget> {
  late final TextEditingController _textEditingController;
  final _scrollController = ScrollController();
  late StreamSubscription<bool> _keyboardSubscription;

  @override
  void initState() {
    super.initState();
    assert(
      ref.exists(widget.inputProvider),
      'InputProvider must be watched before passed to InputWidget',
    );
    if (widget.resetProvider != null) {
      assert(
        ref.exists(widget.resetProvider!),
        'ResetProvider must be watched before passed to InputWidget',
      );
    }
    _textEditingController = TextEditingController(text: widget.initialText);
    final keyboardVisibilityController = KeyboardVisibilityController();
    _keyboardSubscription = keyboardVisibilityController.onChange.listen((
      bool visible,
    ) {
      if (!visible) {
        ref
            .read(widget.inputProvider.notifier)
            .set(_textEditingController.text);
      }
    });
    Future(() {
      ref.read(widget.inputProvider.notifier).set(widget.initialText);
      if (widget.scrollToEndOnInit) {
        _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
      }
    });
  }

  @override
  void dispose() {
    _textEditingController.dispose();
    _keyboardSubscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.resetProvider != null) {
      ref.listen(widget.resetProvider!, (_, text) {
        _setText(text);
      });
    }
    return Focus(
      onFocusChange: (focused) {
        if (!focused) {
          ref
              .read(widget.inputProvider.notifier)
              .set(_textEditingController.text);
        }
      },
      child: TextFormField(
        controller: _textEditingController,
        scrollController: _scrollController,
        decoration: InputDecoration(
          isDense: widget.isDense,
          hintText: widget.hintText,
          errorText: widget.errorText,
          error: widget.error,
          prefixIcon: widget.prefixIcon,
          prefixIconConstraints: widget.prefixIconConstraints,
          suffixIcon:
              _textEditingController.text.isEmpty
                  ? widget.suffixIcon
                  : IconButton(
                    icon: const Icon(Icons.cancel_outlined),
                    color: Colors.grey[400],
                    onPressed: () {
                      _setText('');
                    },
                  ),
          suffixIconConstraints: widget.suffixIconConstraints,
          filled: widget.fillColor != null,
          fillColor: widget.fillColor,
          contentPadding: widget.contentPadding,
        ),
        readOnly: widget.readOnly,
        cursorColor: widget.cursorColor,
        inputFormatters: widget.inputFormatters,
        keyboardType: widget.keyboardType,
        onChanged: (value) {
          if (widget.updateProviderOnChanged) {
            ref.read(widget.inputProvider.notifier).set(value);
          }
          setState(() {});
        },
        onTapOutside: (event) => FocusManager.instance.primaryFocus?.unfocus(),
        obscureText: widget.obscureText,
        autovalidateMode: widget.autovalidateMode,
        validator: widget.validator,
      ),
    );
  }

  void _setText(String text) {
    ref.read(widget.inputProvider.notifier).set(text);
    setState(() {
      _textEditingController.text = text;
    });
  }
}
