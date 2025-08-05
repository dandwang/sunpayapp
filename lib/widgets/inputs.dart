import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_keyboard_visibility/flutter_keyboard_visibility.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../pages/country_picker.dart';
import '../providers/values.dart';
import '../utils/colors.dart';
import 'text.dart';
import 'wrappers.dart';

class InputText extends ConsumerStatefulWidget {
  /// NOTE: inputProvider should be watched before passed to InputWidget
  final InputProvider inputProvider;

  /// reset the state of inputProvider when resetProvider changes
  final StringValueProvider? resetProvider;

  /// the initial text in TextFormField
  final String initialText;

  /// update the state of inputProvider when text changes
  final bool updateInputProviderOnChanged;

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
  final int? maxLength;
  final Color? fillColor;
  final Color? cursorColor;
  final EdgeInsets? contentPadding;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputType? keyboardType;
  final bool obscureText;
  final AutovalidateMode? autovalidateMode;
  final String? Function(String?)? validator;
  final TextStyle? style;
  final TextStyle? hintStyle;

  const InputText({
    super.key,
    required this.inputProvider,
    this.resetProvider,
    this.initialText = '',
    this.updateInputProviderOnChanged = false,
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
    this.maxLength,
    this.fillColor,
    this.cursorColor,
    this.contentPadding,
    this.inputFormatters,
    this.keyboardType,
    this.obscureText = false,
    this.autovalidateMode,
    this.validator,
    this.style,
    this.hintStyle,
  });

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _InputWidgetState();
}

class _InputWidgetState extends ConsumerState<InputText> {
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
          hintStyle: widget.hintStyle,
          errorText: widget.errorText,
          error: widget.error,
          prefixIcon: widget.prefixIcon,
          prefixIconConstraints: widget.prefixIconConstraints,
          suffixIcon:
              _textEditingController.text.isEmpty
                  ? widget.suffixIcon
                  : widget.readOnly
                  ? null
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
        maxLength: widget.maxLength,
        inputFormatters: widget.inputFormatters,
        keyboardType: widget.keyboardType,
        onChanged: (value) {
          if (widget.updateInputProviderOnChanged) {
            ref.read(widget.inputProvider.notifier).set(value);
          }
          setState(() {});
        },
        onTapOutside: (event) => FocusManager.instance.primaryFocus?.unfocus(),
        obscureText: widget.obscureText,
        autovalidateMode: widget.autovalidateMode,
        validator: widget.validator,
        style: widget.style,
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

class InputPhoneNumber extends ConsumerWidget {
  final StringValueProvider countryCodeProvider;
  final InputProvider phoneNumberProvider;
  final String initialPhoneNumber;
  final bool readOnly;
  const InputPhoneNumber({
    super.key,
    required this.countryCodeProvider,
    required this.phoneNumberProvider,
    this.initialPhoneNumber = '',
    this.readOnly = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(phoneNumberProvider);
    final countryCode = ref.watch(countryCodeProvider);
    return BoxWrapper(
      padding: const EdgeInsets.only(left: 16),
      backgroundColor:
          readOnly
              ? AppColors.backgroundInputReadOnly
              : AppColors.backgroundInput,
      child: Row(
        children: [
          AbsorbPointer(
            absorbing: readOnly,
            child: GestureDetector(
              onTap: () async {
                final country = await showCountryPicker(
                  context: ref.context,
                  selectedCountry: countryCode,
                );
                if (country != null) {
                  ref.read(countryCodeProvider.notifier).set(country.code);
                }
              },
              child: Row(
                children: [
                  AppText('+$countryCode', size: AppFontSize.medium),
                  const Icon(
                    Icons.keyboard_arrow_down,
                    size: 18,
                    color: AppColors.text,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 4),
          Container(color: AppColors.text, width: 1, height: 20),
          Expanded(
            child: InputText(
              inputProvider: phoneNumberProvider,
              initialText: initialPhoneNumber,
              isDense: true,
              readOnly: readOnly,
            ),
          ),
        ],
      ),
    );
  }
}
