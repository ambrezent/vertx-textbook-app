import 'dart:io';
import 'package:dio/dio.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:webinar/common/common.dart';
import 'package:webinar/common/components.dart';
import 'package:webinar/common/enums/error_enum.dart';
import 'package:webinar/locator.dart';

import '../data/app_data.dart';
import '../data/app_language.dart';
import 'constants.dart';

class DownloadManager{

  static List<FileSystemEntity> files = [];


  static Future<void> download(String url,Function(int progress) onDownlaod,{CancelToken? cancelToken,String? name,Function? onLoadAtLocal, bool isOpen=true}) async {

    // App-specific directory doesn't require permissions on Android 13+
    String directory = (await getApplicationSupportDirectory()).path;

    
    if(! (await findFile(directory, name ?? url.split('/').last, onLoadAtLocal: onLoadAtLocal )) ){
      
      String token = await AppData.getAccessToken();

      Map<String, String> headers = {
        "Authorization": "Bearer $token",
        "Accept" : "application/json",
        'x-api-key' : Constants.apiKey,
        'x-locale' : locator<AppLanguage>().currentLanguage.toLowerCase(),
      };

      try{
        // Call progress callback with 0 to indicate download started
        onDownlaod(0);
        
        await locator<Dio>().download(
          url, 
          '$directory/${ name ?? url.split('/').last}',
          onReceiveProgress: (count, total) {
            if(total != -1){
              onDownlaod((count / total * 100).toInt());
            }else{
              // If total size is unknown, show incremental progress
              onDownlaod((count ~/ (1024 * 1024)).clamp(0, 99)); // Show MB downloaded up to 99%
            }
          },
          cancelToken: cancelToken,
          options: Options(
            followRedirects: true,
            headers: headers
          )
          
        ).then((value) {

          if(value.statusCode == 200){
            onDownlaod(100); // Ensure we show 100% on completion
            
            if(navigatorKey.currentContext!.mounted){
              backRoute(arguments: '$directory/${ name ?? url.split('/').last}');
            }

            if(isOpen){
              OpenFile.open('$directory/${ name ?? url.split('/').last}');
            }
          }

        });
      }on DioException catch (e) {
        showSnackBar(ErrorEnum.error, e.message);
      }


    } 
    

  }

  static Future<bool> findFile(String directory, String name,{Function? onLoadAtLocal, bool isOpen=true}) async {
    bool state=false;

    files = Directory(directory).listSync().toList();
    
    for (var i = 0; i < files.length; i++) {
      if(files[i].path.contains(name)){
        
        if(onLoadAtLocal != null){
          onLoadAtLocal();
        }

        if(isOpen){
          OpenFile.open(files[i].path);
        }
        return true;
      }
    }

    return state;
  }
}