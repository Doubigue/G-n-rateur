package com.doubigue.testclaude;

public class Compteur {
    private int valeur = 0;
    public int incrementer() { return ++valeur; }
    public int remettreAZero() { valeur = 0; return valeur; }
}
