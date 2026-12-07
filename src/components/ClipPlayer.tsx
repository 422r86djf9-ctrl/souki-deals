// Lecture du clip d'un commerce : sans le son, en boucle, démarrage automatique, plein cadre.
// Lecteur vidéo du navigateur dans une WebView (déjà dans l'appli) : pas de nouveau module, pas de nouveau build.
import { useMemo } from 'react';
import { StyleProp, View, ViewStyle } from 'react-native';
import { WebView } from 'react-native-webview';

type Props = { url: string; style?: StyleProp<ViewStyle>; onError?: () => void };

export function ClipPlayer({ url, style, onError }: Props) {
  const html = useMemo(
    () => `<!doctype html><html><head>
<meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1">
<style>html,body{margin:0;height:100%;background:#000;overflow:hidden}video{width:100%;height:100%;object-fit:cover;display:block}</style>
</head><body>
<video id="v" src=${JSON.stringify(url)} autoplay muted loop playsinline webkit-playsinline preload="auto" disablepictureinpicture controlslist="nodownload nofullscreen noremoteplayback"></video>
<script>
 var v=document.getElementById('v');
 v.muted=true;v.volume=0;
 function go(){var p=v.play();if(p&&p.catch)p.catch(function(){});}
 v.addEventListener('canplay',go);go();
 v.addEventListener('error',function(){window.ReactNativeWebView&&window.ReactNativeWebView.postMessage('error');});
</script></body></html>`,
    [url],
  );

  return (
    <View style={[{ overflow: 'hidden', backgroundColor: '#000' }, style]} pointerEvents="none">
      <WebView
        source={{ html, baseUrl: 'https://soukideals.com' }}
        originWhitelist={['*']}
        javaScriptEnabled
        allowsInlineMediaPlayback
        mediaPlaybackRequiresUserAction={false}
        allowsFullscreenVideo={false}
        scrollEnabled={false}
        bounces={false}
        setSupportMultipleWindows={false}
        style={{ flex: 1, backgroundColor: '#000' }}
        onMessage={(e) => {
          if (e.nativeEvent.data === 'error') onError?.();
        }}
        onError={() => onError?.()}
      />
    </View>
  );
}
