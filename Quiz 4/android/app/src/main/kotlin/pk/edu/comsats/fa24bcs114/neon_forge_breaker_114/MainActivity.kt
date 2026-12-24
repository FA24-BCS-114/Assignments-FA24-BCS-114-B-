package pk.edu.comsats.fa24bcs114.neon_forge_breaker_114

import android.media.AudioAttributes
import android.media.MediaPlayer
import android.media.SoundPool
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "neon_forge_114/audio"
    private var soundPool: SoundPool? = null
    private val soundIds = mutableMapOf<String, Int>()
    private var bgmPlayer: MediaPlayer? = null
    private var sfxEnabled: Boolean = true
    private var bgmEnabled: Boolean = true
    private var bgmShouldPlay: Boolean = false

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        initSoundPool()

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "playSfx" -> {
                        val name = call.argument<String>("name") ?: ""
                        val volume = (call.argument<Double>("volume") ?: 0.85).toFloat()
                        playSfx(name, volume)
                        result.success(null)
                    }
                    "startBgm" -> {
                        bgmShouldPlay = true
                        startBgm()
                        result.success(null)
                    }
                    "stopBgm" -> {
                        bgmShouldPlay = false
                        stopBgm()
                        result.success(null)
                    }
                    "setSfxEnabled" -> {
                        sfxEnabled = call.argument<Boolean>("enabled") ?: true
                        result.success(null)
                    }
                    "setBgmEnabled" -> {
                        bgmEnabled = call.argument<Boolean>("enabled") ?: true
                        if (bgmEnabled && bgmShouldPlay) {
                            startBgm()
                        } else {
                            stopBgm()
                        }
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun initSoundPool() {
        val attrs = AudioAttributes.Builder()
            .setUsage(AudioAttributes.USAGE_GAME)
            .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
            .build()

        soundPool = SoundPool.Builder()
            .setMaxStreams(10)
            .setAudioAttributes(attrs)
            .build()

        val sfxFiles = listOf("shoot", "bounce", "break", "powerup", "victory", "gameover")
        for (name in sfxFiles) {
            try {
                val afd = assets.openFd("flutter_assets/assets/audio/$name.wav")
                val id = soundPool?.load(afd, 1)
                if (id != null && id > 0) {
                    soundIds[name] = id
                }
                afd.close()
            } catch (_: Exception) {
                // Gracefully ignore missing asset during non-bundled runs
            }
        }
    }

    private fun playSfx(name: String, volume: Float) {
        if (!sfxEnabled) return
        val id = soundIds[name] ?: return
        soundPool?.play(id, volume, volume, 1, 0, 1.0f)
    }

    private fun startBgm() {
        if (!bgmEnabled) return
        try {
            if (bgmPlayer == null) {
                val afd = assets.openFd("flutter_assets/assets/audio/bgm.wav")
                bgmPlayer = MediaPlayer().apply {
                    setAudioAttributes(
                        AudioAttributes.Builder()
                            .setUsage(AudioAttributes.USAGE_GAME)
                            .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
                            .build()
                    )
                    setDataSource(afd.fileDescriptor, afd.startOffset, afd.length)
                    isLooping = true
                    setVolume(0.32f, 0.32f)
                    prepare()
                }
                afd.close()
            }
            if (bgmPlayer?.isPlaying == false) {
                bgmPlayer?.start()
            }
        } catch (_: Exception) {
            // Gracefully ignore if BGM cannot start
        }
    }

    private fun stopBgm() {
        try {
            if (bgmPlayer?.isPlaying == true) {
                bgmPlayer?.pause()
            }
        } catch (_: Exception) {
        }
    }

    override fun onPause() {
        super.onPause()
        stopBgm()
    }

    override fun onResume() {
        super.onResume()
        if (bgmEnabled && bgmShouldPlay) {
            startBgm()
        }
    }

    override fun onDestroy() {
        bgmPlayer?.release()
        bgmPlayer = null
        soundPool?.release()
        soundPool = null
        super.onDestroy()
    }
}
