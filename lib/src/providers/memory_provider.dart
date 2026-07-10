import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:path/path.dart' as p;
import '../core/composition.dart';
import '../core/image_asset.dart';
import 'load_fonts.dart';
import 'load_image.dart';
import 'lottie_provider.dart';

@immutable
class MemoryLottie extends LottieProvider {
  MemoryLottie(
    this.bytes, {
    super.imageProviderFactory,
    super.decoder,
    super.backgroundLoading,
  });

  final Uint8List bytes;

  @override
  Future<LottieComposition> load({BuildContext? context}) {
    return activeLottieCache.putIfAbsent(
      this,
      () => _compose(bytes),
      restoreFromBytes: _compose,
      sourceBytes: bytes,
    );
  }

  Future<LottieComposition> _compose(Uint8List rawBytes) async {
    LottieComposition composition;
    if (backgroundLoading) {
      composition = await compute(parseJsonBytes, (rawBytes, decoder));
    } else {
      composition = await LottieComposition.fromBytes(
        rawBytes,
        decoder: decoder,
      );
    }
    for (var image in composition.images.values) {
      image.loadedImage ??= await _loadImage(composition, image);
    }

    await ensureLoadedFonts(composition);

    return composition;
  }

  Future<ui.Image?> _loadImage(
    LottieComposition composition,
    ImageAsset lottieImage,
  ) {
    var imageProvider = getImageProvider(lottieImage);

    imageProvider ??= AssetImage(
      p.join(lottieImage.dirName, lottieImage.fileName),
    );

    return loadImage(composition, lottieImage, imageProvider);
  }

  @override
  bool operator ==(Object other) {
    if (other.runtimeType != runtimeType) return false;

    //TODO(xha): compare bytes content
    return other is MemoryLottie && other.bytes == bytes;
  }

  @override
  int get hashCode => bytes.hashCode;

  @override
  String toString() => '$runtimeType(bytes: ${bytes.length})';
}
