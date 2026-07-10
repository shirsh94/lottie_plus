import 'dart:async';
import 'dart:ui' as ui;
import 'package:flutter/widgets.dart';
import '../core/composition.dart';
import '../core/image_asset.dart';

typedef LottieImageProviderFactory = ImageProvider? Function(ImageAsset);

Future<ui.Image?> loadImage(
  LottieComposition composition,
  ImageAsset lottieImage,
  ImageProvider provider,
) {
  var completer = Completer<ui.Image?>();
  var imageStream = provider.resolve(ImageConfiguration.empty);
  late ImageStreamListener listener;
  listener = ImageStreamListener(
    (image, synchronousLoaded) {
      imageStream.removeListener(listener);

      completer.complete(image.image);
    },
    onError: (dynamic e, _) {
      imageStream.removeListener(listener);

      composition.addWarning('Failed to load image ${lottieImage.id}: $e');
      completer.complete();
    },
  );
  imageStream.addListener(listener);

  return completer.future;
}

ImageProvider? fromDataUri(String filePath) {
  if (filePath.startsWith('data:')) {
    return MemoryImage(Uri.parse(filePath).data!.contentAsBytes());
  }
  return null;
}
