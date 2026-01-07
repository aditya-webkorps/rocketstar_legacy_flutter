import 'package:flutter/material.dart';

class AuthInputField extends StatelessWidget {
  final TextInputType inputType;
  final TextEditingController controller;
  final AutovalidateMode autovalidateMode;
  final String? labelText;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;
  final Function(bool)? onFocusChange;
  final Function()? onEditingComplete;
  final Widget? suffix;
  final bool? obscureText;
  final TextInputAction? textInputAction;

  AuthInputField({
    Key? key,
    this.inputType = TextInputType.name,
    this.autovalidateMode = AutovalidateMode.disabled,
    required this.controller,
    this.labelText,
    this.validator,
    this.onChanged,
    this.onFocusChange,
    this.suffix,
    this.onEditingComplete,
    this.obscureText = false,
    this.textInputAction = TextInputAction.go,
  }) : super(key: key);

  final FocusNode _focus = new FocusNode();

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: ThemeData(primaryColor: Theme.of(context).secondaryHeaderColor),
      child: FocusableActionDetector(
        onFocusChange: (value) => onFocusChange!(value),
        focusNode: _focus,
        child: TextFormField(
          controller: controller,
          keyboardType: inputType,
          autocorrect: false,
          autofocus: false,
          obscureText: obscureText!,
          textInputAction: textInputAction,
          onEditingComplete: () {
            _focus.unfocus();
            if (onEditingComplete != null) onEditingComplete!();
          },
          autovalidateMode: autovalidateMode,
          decoration: InputDecoration(
            suffixIcon: suffix != null
                ? Transform.scale(scale: 0.5, child: suffix)
                : null,
            labelText: labelText,
            border: OutlineInputBorder(
              borderSide:
                  BorderSide(color: Theme.of(context).secondaryHeaderColor),
            ),
            errorBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Theme.of(context).colorScheme.error),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide:
                  BorderSide(color: Theme.of(context).secondaryHeaderColor),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Theme.of(context).colorScheme.error),
            ),
            errorStyle: Theme.of(context)
                .primaryTextTheme
                .titleSmall
                ?.copyWith(color: Theme.of(context).colorScheme.error),
          ),
          onChanged: onChanged,
          validator: validator,
        ),
      ),
    );
  }
}
