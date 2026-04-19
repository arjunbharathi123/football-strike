import 'dart:io';
import 'package:image/image.dart' as img;

void main() {
  final files = ['assets/images/messi.png', 'assets/images/ronaldo.png', 'assets/images/football.png'];

  for (var filePath in files) {
    if (File(filePath).existsSync()) {
      print('Fixing \$filePath');
      final bytes = File(filePath).readAsBytesSync();
      var image = img.decodeImage(bytes);

      if (image != null) {
        // Create an empty transparent 4-channel image
        var dst = img.Image(width: image.width, height: image.height, numChannels: 4);
        
        for (var y = 0; y < image.height; y++) {
          for (var x = 0; x < image.width; x++) {
            var p = image.getPixel(x, y);
            // If it's NOT white
            if (!(p.r > 200 && p.g > 200 && p.b > 200)) {
              dst.setPixelRgba(x, y, p.r as num, p.g as num, p.b as num, 255);
            } else {
              dst.setPixelRgba(x, y, 0, 0, 0, 0); // Transparent
            }
          }
        }
        
        File(filePath).writeAsBytesSync(img.encodePng(dst));
        print('Saved new transparent \$filePath.');
      }
    }
  }
}
