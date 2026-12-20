package com.negocil.ieca_hinario.mobile

import android.os.Bundle
import androidx.activity.enableEdgeToEdge
import io.flutter.embedding.android.FlutterFragmentActivity

// FlutterFragmentActivity é uma ComponentActivity, o que permite usar enableEdgeToEdge().
class MainActivity : FlutterFragmentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        // Ponta a ponta em todas as versões do Android (no 15+ já é obrigatório).
        // As barras ficam transparentes e o Flutter trata os recuos (SafeArea, AppBar, NavigationBar).
        enableEdgeToEdge()
        super.onCreate(savedInstanceState)
    }
}
