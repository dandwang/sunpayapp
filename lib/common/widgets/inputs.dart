import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/values.dart';

class TextFieldInput extends ConsumerStatefulWidget {
  final String? id;

  /// sync with the input text
  final ValueProvider<String> inputProvider;

  /// reset the input text
  final ValueProvider<String>? resetProvider;

  /// desensitize the input text
  final String? Function(String?)? desensitizer;

  /// the widget covers input text to display the desensitized text
  final Widget Function(String)? desensitizedTextCover;

  /// the initial text
  final String? initialText;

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
  final String? forceErrorText;
  final int? maxLength;
  final Color? fillColor;
  final Color? cursorColor;
  final EdgeInsets? contentPadding;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputType? keyboardType;
  final TextCapitalization? textCapitalization;
  final bool obscureText;
  final AutovalidateMode? autovalidateMode;
  final String? Function(String?)? validator;
  final int? maxLines;
  final TextStyle? style;
  final TextStyle? hintStyle;

  const TextFieldInput({
    super.key,
    this.id,
    required this.inputProvider,
    this.resetProvider,
    this.desensitizer,
    this.desensitizedTextCover,
    this.initialText,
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
    this.forceErrorText,
    this.maxLength,
    this.fillColor,
    this.cursorColor,
    this.contentPadding,
    this.inputFormatters,
    this.keyboardType,
    this.textCapitalization,
    this.obscureText = false,
    this.autovalidateMode,
    this.validator,
    this.maxLines = 1,
    this.style,
    this.hintStyle,
  });

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _TextFieldInputState();
}

class _TextFieldInputState extends ConsumerState<TextFieldInput>
    with AutomaticKeepAliveClientMixin {
  final _inputController = TextEditingController();
  final _scrollController = ScrollController();
  bool _focused = false;
  String? _desensitizedText;
  AutovalidateMode? _autovalidateMode;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();

    _inputController.addListener(_inputListener);

    Future(() {
      final currentText = ref.read(widget.inputProvider);
      _setText(widget.initialText ?? currentText);
      if (widget.scrollToEndOnInit) {
        _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
      }
    });
  }

  @override
  void dispose() {
    _inputController.removeListener(_inputListener);
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    // keep providers alive in this widget's lifecycle
    ref.watch(widget.inputProvider);

    if (widget.resetProvider case final resetProvider?) {
      ref.listen(resetProvider, (_, newText) {
        _setText(newText);
        setState(() {
          // only apply autovalidate mode on non-empty text
          _autovalidateMode = newText.isNotEmpty
              ? widget.autovalidateMode
              : null;
        });
      });
    }
    return Focus(
      onFocusChange: (focused) {
        if (!focused) {
          setState(() {});
        }
        // only use autovalidate mode on focus to prevent showing error text after reset
        setState(() {
          _autovalidateMode = focused ? widget.autovalidateMode : null;
        });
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
              suffixIcon: _suffixIcon,
            ),
            enabled: !widget.readOnly,
            cursorColor: widget.cursorColor,
            maxLength: widget.maxLength,
            inputFormatters: widget.inputFormatters,
            keyboardType: widget.keyboardType,
            textCapitalization: widget.textCapitalization ?? TextCapitalization.none,
            onChanged: (value) {
              // sync suffix icon state with controller's text
              setState(() {});
            },
            onTapOutside: (event) =>
                FocusManager.instance.primaryFocus?.unfocus(),
            obscureText: widget.obscureText,
            autovalidateMode: _autovalidateMode,
            validator: widget.validator,
            forceErrorText: widget.forceErrorText,
            maxLines: widget.maxLines,
            style: widget.style,
          ),
          if (_shouldShowDesensitizedText)
            widget.desensitizedTextCover!(_desensitizedText!),
        ],
      ),
    );
  }

  void _inputListener() {
    final newText = _inputController.text;
    ref.read(widget.inputProvider.notifier).set(newText);
    if (widget.desensitizer case final desensitizer?) {
      setState(() {
        _desensitizedText = desensitizer(newText);
      });
    }
  }

  void _setText(String text) {
    _inputController.text = text;
  }

  // String get _initialText {
  //   // NOTE: the priority: inputProvider > resetProvider > widget.initialText
  //   if (ref.read(widget.inputProvider) case final text?) return text;
  //   if (widget.resetProvider case final resetProvider?) {
  //     if (ref.read(resetProvider) case final text?) return text;
  //   }
  //   return widget.initialText ?? '';
  // }

  bool get _shouldShowDesensitizedText =>
      !_focused &&
      widget.desensitizedTextCover != null &&
      (_desensitizedText?.isNotEmpty ?? false);

  Widget? get _suffixIcon => widget.readOnly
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
}

class PhoneNumberInput extends ConsumerStatefulWidget {
  final NullableValueProvider<String> countryDialCodeProvider;
  final ValueProvider<String> phoneNumberInputProvider;
  final ValueProvider<String>? phoneNumberResetProvider;
  final String? initialCountryDialCode;
  final String? initialPhoneNumber;
  final AutovalidateMode? autovalidateMode;
  final String? Function(String?)? validator;
  final String? Function(String?)? desensitizer;
  final Widget Function(String)? desensitizedTextCover;
  final String? forceErrorText;
  final bool readOnly;
  final List<TextInputFormatter>? inputFormatters;
  final VoidCallback? onSelectCountryCode;

  const PhoneNumberInput({
    super.key,
    required this.countryDialCodeProvider,
    required this.phoneNumberInputProvider,
    this.phoneNumberResetProvider,
    this.initialCountryDialCode,
    this.initialPhoneNumber,
    this.autovalidateMode,
    this.validator,
    this.desensitizer,
    this.desensitizedTextCover,
    this.forceErrorText,
    this.readOnly = false,
    this.inputFormatters,
    this.onSelectCountryCode,
  });

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _PhoneNumberInputState();
}

class _PhoneNumberInputState extends ConsumerState<PhoneNumberInput>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    Future(() {
      final countryDialCode = ref.read(widget.countryDialCodeProvider);
      if (countryDialCode == null) {
        ref
            .read(widget.countryDialCodeProvider.notifier)
            .set(widget.initialCountryDialCode);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final countryDialCode = ref.watch(widget.countryDialCodeProvider);
    return Row(
      children: [
        AbsorbPointer(
          absorbing: widget.readOnly,
          child: GestureDetector(
            onTap: widget.onSelectCountryCode,
            child: Row(
              children: [
                if (countryDialCode != null) Text('+$countryDialCode'),
                const Icon(Icons.arrow_drop_down),
              ],
            ),
          ),
        ),
        Container(color: Colors.grey, width: 1, height: 20),
        Expanded(
          child: TextFieldInput(
            inputProvider: widget.phoneNumberInputProvider,
            resetProvider: widget.phoneNumberResetProvider,
            initialText: widget.initialPhoneNumber,
            autovalidateMode: widget.autovalidateMode,
            validator: widget.validator,
            desensitizer: widget.desensitizer,
            desensitizedTextCover: widget.desensitizedTextCover,
            forceErrorText: widget.forceErrorText,
            readOnly: widget.readOnly,
            keyboardType: TextInputType.number,
            inputFormatters:
                widget.inputFormatters ??
                [LengthLimitingTextInputFormatter(15)],
          ),
        ),
      ],
    );
  }
}
