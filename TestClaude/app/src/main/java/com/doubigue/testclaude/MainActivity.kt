package com.doubigue.testclaude

import android.app.Activity
import android.os.Bundle
import android.view.Gravity
import android.widget.Button
import android.widget.LinearLayout
import android.widget.TextView

class MainActivity : Activity() {
    private val compteur = Compteur()

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val texte = TextView(this).apply { text = "Clics : 0"; textSize = 32f; gravity = Gravity.CENTER }
        val bouton = Button(this).apply {
            text = "Cliquez-moi"
            setOnClickListener { texte.text = "Clics : ${compteur.incrementer()}" }
        }
        setContentView(LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER
            addView(texte)
            addView(bouton)
        })
    }
}
