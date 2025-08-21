import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../pages/country_picker.dart';
import '../providers/values.dart';
import '../utils/colors.dart';
import 'text.dart';
import 'wrappers.dart';

class InputText extends ConsumerStatefulWidget {
  final String? id;

  /// NOTE: inputProvider should be watched before passed to InputWidget
  final InputProvider inputProvider;

  /// reset the state of inputProvider when resetProvider changes
  final StringValueProvider? resetProvider;

  /// the initial text in TextFormField
  final String? initialText;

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
  final int? maxLines;
  final TextStyle? style;
  final TextStyle? hintStyle;

  const InputText({
    super.key,
    this.id,
    required this.inputProvider,
    this.resetProvider,
    this.initialText,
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
    this.maxLines = 1,
    this.style,
    this.hintStyle,
  });

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _InputTextState();
}

class _InputTextState extends ConsumerState<InputText> {
  late final TextEditingController _textEditingController;
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    assert(
      ref.exists(widget.inputProvider),
      'InputProvider must be watched before passed to InputWidget',
    );
    // InputText may be disposed by flutter at any time
    // read the initial text from widget.initialText or
    // from the last survived InputProvider
    _textEditingController = TextEditingController(
      text: widget.initialText ?? ref.read(widget.inputProvider),
    );
    Future(() {
      if (widget.initialText case final initialText?) {
        // sync initial text with InputProvider
        ref.read(widget.inputProvider.notifier).set(initialText);
      }
      if (widget.scrollToEndOnInit) {
        _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
      }
    });
  }

  @override
  void dispose() {
    _textEditingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.resetProvider case final resetProvider?) {
      ref.listen(resetProvider, (_, text) {
        _setText(text);
      });
    }
    final suffixIcon = switch (widget.readOnly) {
      true => null,
      _ => switch (_textEditingController.text.isEmpty) {
        true => widget.suffixIcon,
        _ => IconButton(
          icon: const Icon(Icons.cancel_outlined),
          color: Colors.grey,
          onPressed: () {
            ref.read(widget.inputProvider.notifier).set('');
            setState(() {
              _textEditingController.text = '';
            });
          },
        ),
      },
    };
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
          suffixIconConstraints: widget.suffixIconConstraints,
          filled: widget.fillColor != null,
          fillColor: widget.fillColor,
          contentPadding: widget.contentPadding,
          suffixIcon: suffixIcon,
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
        maxLines: widget.maxLines,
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
