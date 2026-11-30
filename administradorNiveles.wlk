import mapa.*
import personajes.*


object administradorNiveles {
    const niveles = [nivel1, nivel2, nivel3]
    var indiceActual = 0

    method nivelActual() {
        return niveles.get(indiceActual)
    }

    method avanzarNivel() {
        if (self.haySiguienteNivel()) {
            indiceActual += 1
        }
    }

    method haySiguienteNivel() {
        return indiceActual < niveles.size() - 1
    }

    method reiniciar() {
        indiceActual = 0
    }

    method numeroNivelActual() {
        return indiceActual + 1
    }

    method generarEnemigosActuales() {
        self.nivelActual().generarEnemigos()
    }

    method moverEnemigos() {
        self.nivelActual().moverEnemigos()
    }

    method avanzarAnimacionesEnemigos() {
        self.nivelActual().avanzarAnimacionesEnemigos()
    }

    method esSiguienteNivel() {
        return self.nivelActual().esSiguienteNivel()
    }

    method esFinalDelJuego() {
        return self.numeroNivelActual() == niveles.size() &&
            self.nivelActual().terminoNivel()
    }

    method reiniciarGeneradorActual() {
        self.nivelActual().reiniciarGenerador()
    }

    method eliminar(personaje) {
        self.nivelActual().eliminar(personaje)
    }

    method fijarEnemigo(heroe, casillero) {
        self.nivelActual().fijarEnemigo(heroe, casillero)
    }
}