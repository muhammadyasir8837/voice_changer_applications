import 'dart:io';
import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';

import 'package:ffmpeg_kit_flutter_new/return_code.dart';
import 'package:path_provider/path_provider.dart';

class AudioEffectService {
  static String _getFilter(String effectName, double speed, double pitch) {
    switch (effectName.toLowerCase()) {
      case 'robot':
        return "afftfilt=real='hypot(re,im)*sin(0)':imag='hypot(re,im)*cos(0)':win_size=512:overlap=0.75";

      case 'helium':
        return "asetrate=44100*1.8,aresample=44100,atempo=0.56";

      case 'giant':
        return "asetrate=44100*0.6,aresample=44100,atempo=1.67";

      case 'android':
        return "asetrate=44100*1.2,aresample=44100,atempo=0.83,flanger";

      case 'drunk':
        return "vibrato=f=3:d=0.5,aecho=0.8:0.5:50:0.3";

      case 'cave':
        return "aecho=0.8:0.9:1000|1800:0.3|0.25";

      case 'echo':
        return "aecho=0.8:0.8:300|600:0.4|0.3";

      case 'radio':
        return "highpass=f=300,lowpass=f=3000,volume=1.5,aecho=0.3:0.2:20:0.1";

      case 'chipmunk':
        return "asetrate=44100*2.0,aresample=44100,atempo=0.5";

      case 'demon':
        return "asetrate=44100*0.4,aresample=44100,atempo=2.5";

      case 'alien':
        return "vibrato=f=10:d=1.0,flanger=delay=5:depth=5,aecho=0.6:0.5:80:0.5";

      case 'whisper':
        return "highpass=f=200,lowpass=f=8000,volume=0.4,aecho=0.3:0.2:10:0.1";

      case 'deep':
        return "asetrate=44100*0.65,aresample=44100,atempo=1.54,bass=g=5";

      case 'chorus':
        return "chorus=0.5:0.9:50|60|70:0.4|0.3|0.3:0.25|0.2|0.2:2|3|4";

      case 'vintage':
        return "highpass=f=200,lowpass=f=2500,aecho=0.4:0.3:30:0.2,volume=1.2";

      case 'telephone':
        return "highpass=f=300,lowpass=f=2400,volume=2.0,aecho=0.2:0.1:10:0.1";

      default:
        final atempoFilter = _buildAtempo(speed);
        return "asetrate=44100*$pitch,aresample=44100,$atempoFilter";
    }
  }

  static String _buildAtempo(double speed) {
    if (speed >= 0.5 && speed <= 2.0) {
      return "atempo=$speed";
    } else if (speed < 0.5) {
      return "atempo=0.5,atempo=${(speed / 0.5).toStringAsFixed(2)}";
    } else {
      return "atempo=2.0,atempo=${(speed / 2.0).toStringAsFixed(2)}";
    }
  }

  static Future<String> applyEffect({
    required String inputPath,
    required double speed,
    required double pitch,
    required String effectName,
  }) async {
    final dir = await getApplicationDocumentsDirectory();
    final outputPath =
        '${dir.path}/${effectName}_${DateTime.now().millisecondsSinceEpoch}.mp3';

    final outputFile = File(outputPath);
    if (await outputFile.exists()) {
      await outputFile.delete();
    }

    final filter = _getFilter(effectName, speed, pitch);

    final command =
        '-i "$inputPath" -af "$filter" -ar 44100 -ac 1 -b:a 128k "$outputPath"';

    final session = await FFmpegKit.execute(command);
    final returnCode = await session.getReturnCode();

    if (!ReturnCode.isSuccess(returnCode)) {
      final logs = await session.getLogs();
      final errorMsg = logs.map((l) => l.getMessage()).join('\n');
      throw Exception("FFmpeg failed: $errorMsg");
    }

    if (!await outputFile.exists()) {
      throw Exception("Output file was not created");
    }

    return outputPath;
  }
}
