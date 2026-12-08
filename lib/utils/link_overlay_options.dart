import 'package:flutter/material.dart';

typedef CustomLinkButtonBuilder = Widget Function(
  String href,
  VoidCallback onPressed,
);

typedef CustomTextStyleBuilder = TextStyle Function(bool isEnabled);

class LinkOverlayOptions {
  final LinkTooltipOverlayOptions tooltipOptions;
  final LinkEditDialogOverlayOptions editDialogOptions;

  const LinkOverlayOptions({
    this.tooltipOptions = const LinkTooltipOverlayOptions(),
    this.editDialogOptions = const LinkEditDialogOverlayOptions(),
  });
}

class LinkTooltipOverlayOptions {
  final CustomLinkButtonBuilder? removeLinkButtonBuilder;
  final CustomLinkButtonBuilder? editLinkButtonBuilder;
  final String linkPrefixLabel;
  final String editLinkLabel;
  final String removeLinkTooltipMessage;
  final TextStyle? linkPrefixLabelStyle;
  final TextStyle? linkLabelStyle;
  final TextStyle? editLinkLabelStyle;
  final Color? backgroundColor;
  final Color? borderColor;
  final double tooltipBaseWidth;
  final double tooltipHeight;
  final double tooltipMarginTop;
  final double tooltipHorizontalMargin;

  const LinkTooltipOverlayOptions({
    this.removeLinkButtonBuilder,
    this.editLinkButtonBuilder,
    this.tooltipBaseWidth = 565.0,
    this.tooltipHeight = 50.0,
    this.tooltipMarginTop = 4.0,
    this.tooltipHorizontalMargin = 10.0,
    this.linkPrefixLabel = 'Go to:',
    this.editLinkLabel = 'Change',
    this.removeLinkTooltipMessage = 'Remove link',
    this.linkPrefixLabelStyle,
    this.linkLabelStyle,
    this.editLinkLabelStyle,
    this.backgroundColor,
    this.borderColor,
  });
}

class LinkEditDialogOverlayOptions {
  final double dialogBaseWidth;
  final double dialogHeight;
  final double dialogMarginTop;
  final double dialogHorizontalMargin;
  final String hintText;
  final String hintUrl;
  final String applyButtonLabel;
  final String rejectedUrlErrorText;
  final TextStyle? hintTextStyle;
  final TextStyle? inputTextStyle;
  final CustomTextStyleBuilder? applyButtonTextStyle;
  final Color? inputBackgroundColor;
  final Color? backgroundColor;
  final Color? cursorColor;
  final Widget? textPrefixIcon;
  final Widget? urlPrefixIcon;
  final InputBorder? border;
  final InputBorder? enabledBorder;
  final InputBorder? focusedBorder;
  final EdgeInsetsGeometry? dialogPadding;

  const LinkEditDialogOverlayOptions({
    this.dialogBaseWidth = 411.0,
    this.dialogHeight = 120.0,
    this.dialogMarginTop = 4.0,
    this.dialogHorizontalMargin = 10.0,
    this.hintText = 'Text',
    this.hintUrl = 'Type or paste a link',
    this.applyButtonLabel = 'Apply',
    this.rejectedUrlErrorText = 'This type of link is not allowed!',
    this.hintTextStyle,
    this.inputTextStyle,
    this.applyButtonTextStyle,
    this.inputBackgroundColor,
    this.cursorColor,
    this.backgroundColor,
    this.textPrefixIcon,
    this.urlPrefixIcon,
    this.border,
    this.enabledBorder,
    this.focusedBorder,
    this.dialogPadding,
  });
}
