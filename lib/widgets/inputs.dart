import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../pages/country_picker.dart';
import '../providers/inputs.dart';
import '../providers/values.dart';
import '../utils/colors.dart';
import 'text.dart';
import 'wrappers.dart';

class AppTextInput extends ConsumerStatefulWidget {
  final String? id;

  /// sync with the input text
  final TextInputProvider inputProvider;

  /// reset the input text
  final TextResetProvider? resetProvider;

  /// desensitize the input text
  final String Function(String)? desensitizer;

  /// the desensitization widget covers input text to display the desensitized text
  final Widget Function(String)? desensitizationWidget;

  /// the initial text
  final String? initialText;

  /// update the state of inputProvider when input text changes
  final bool updateInputProviderOnChanged;

  /// scroll the text to the end on init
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

  const AppTextInput({
    super.key,
    this.id,
    required this.inputProvider,
    this.resetProvider,
    this.desensitizer,
    this.desensitizationWidget,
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

class _InputTextState extends ConsumerState<AppTextInput> {
  late final TextEditingController _inputController;
  final _scrollController = ScrollController();
  var _focused = false;
  var _desensitizedText = '';

  @override
  void initState() {
    super.initState();
    assert(
      ref.exists(widget.inputProvider),
      'InputProvider must be watched before passed to AppTextInput',
    );
    // AppTextInput may be disposed by flutter at any time
    // we should recover the state by reading the initial text
    // from widget.initialText or
    // from the last survived InputProvider
    _inputController = TextEditingController(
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
    if (widget.resetProvider case final resetProvider?) {
      ref.listenManual(resetProvider, (_, text) {
        _setText(text);
      });
    }
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final showDesensitizedText = _desensitizedText.isNotEmpty && !_focused;
    final suffixIcon = widget.readOnly
        ? null
        : _inputController.text.isEmpty
        ? widget.suffixIcon
        : IconButton(
            icon: const Icon(Icons.cancel_outlined),
            color: Colors.grey,
            onPressed: () {
              _setText('');
            },
          );
    return Focus(
      onFocusChange: (focused) {
        if (!focused) {
          _setText(_inputController.text);
        }
        // setState until keyboard show/hide animation completes
        Future.delayed(
          const Duration(milliseconds: 300),
          () => setState(() {
            _focused = focused;
          }),
        );
      },
      child: Stack(
        children: [
          TextFormField(
            controller: _inputController,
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
            enabled: !widget.readOnly,
            cursorColor: widget.cursorColor,
            maxLength: widget.maxLength,
            inputFormatters: widget.inputFormatters,
            keyboardType: widget.keyboardType,
            onChanged: (value) {
              if (widget.updateInputProviderOnChanged) {
                ref.read(widget.inputProvider.notifier).set(value);
              }
            },
            onTapOutside: (event) =>
                FocusManager.instance.primaryFocus?.unfocus(),
            obscureText: widget.obscureText,
            autovalidateMode: widget.autovalidateMode,
            validator: widget.validator,
            maxLines: widget.maxLines,
            style: widget.style,
          ),
          if (showDesensitizedText && widget.desensitizationWidget != null)
            widget.desensitizationWidget!(_desensitizedText),
        ],
      ),
    );
  }

  void _setText(String text) {
    _inputController.text = text;
    ref.read(widget.inputProvider.notifier).set(text);
    if (widget.desensitizer case final desensitizer?) {
      setState(() {
        _desensitizedText = desensitizer(text);
      });
    }
  }
}

class InputPhoneNumber extends ConsumerWidget {
  final StringValueProvider countryCodeProvider;
  final TextInputProvider phoneNumberProvider;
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
      backgroundColor: readOnly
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
            child: AppTextInput(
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
