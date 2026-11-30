import vida.*
import wollok.game.*
import personajes.*
import direcciones.*
import mapa.*
import cosasEntorno.*
import administradorNiveles.*
import menu.*
import musica.*



object inicializador {

    var secuenciaPendiente = null

    const transicion = game.tick(
        1500,
        { self.ejecutarTransicion() },
        false
    )

    const animacionMovimientoGuerrero = game.tick(
        100,
        { guerrero.estado().avanzarFrame(guerrero) },
        false
    )

    const aparicionEnemigos = game.tick(10000,{ administradorNiveles.generarEnemigosActuales()},false)

    const animacionEnemigos = game.tick(100,{administradorNiveles.avanzarAnimacionesEnemigos()},false)

    const movimientoEnemigos = game.tick(1500,{administradorNiveles.moverEnemigos()},false)


    const manzanasAleatorias = game.tick(
        18000,
        {
            if (administradorNiveles.numeroNivelActual() < 3) {
                generadorDeManzanas.generar(0, guerrero)
            }
        },
        false
    )

    const verificarCambioNivel = game.tick(
        500,
        { self.verificarAvance() },
        false
    )

    method verificarAvance() {
        if (administradorNiveles.esFinalDelJuego()) {

            secuenciaPendiente = imagenes4
            verificarCambioNivel.stop()
            transicion.start()
        }

        else if (administradorNiveles.esSiguienteNivel()) {

            secuenciaPendiente = secuencias.get(
                administradorNiveles.numeroNivelActual()
            )

            verificarCambioNivel.stop()
            transicion.start()
        }
    }

    method reiniciarNivelActual() {
        administradorNiveles.nivelActual().borrarMapa()
        inventarios.reiniciar()
        administradorNiveles.reiniciarGeneradorActual()
        generadorDeManzanas.reiniciar()
        generadorDePociones.reiniciar()
        generadorCrafteo.reiniciar()
        guerrero.reiniciar()
    }

    method ejecutarTransicion() {
        transicion.stop()

        administradorNiveles.nivelActual().borrarMapa()

        administradorNiveles.reiniciarGeneradorActual()
        generadorDeManzanas.reiniciar()
        generadorDePociones.reiniciar()
        generadorCrafteo.reiniciarProgreso()

        menu.cambiarPantalla(secuenciaPendiente)
        secuenciaPendiente = null
    }

    method iniciarTicks() {
        animacionMovimientoGuerrero.start()
        animacionEnemigos.start()
        movimientoEnemigos.start()
        manzanasAleatorias.start()
        aparicionEnemigos.start()
        verificarCambioNivel.start()
    }

    method detenerTicks() {
        animacionMovimientoGuerrero.stop()
        aparicionEnemigos.stop()
        animacionEnemigos.stop()
        movimientoEnemigos.stop()
        manzanasAleatorias.stop()
        verificarCambioNivel.stop()
    }

    method preparar() {
        administradorNiveles.nivelActual().dibujarMapa()
    }
    
    method configurarControles(){
        keyboard.e().onPressDo({ guerrero.interactuar() })
        keyboard.t().onPressDo({ guerrero.transformar() })

        keyboard.left().onPressDo({ guerrero.mover(izquierda) })
        keyboard.right().onPressDo({ guerrero.mover(derecha) })
        keyboard.up().onPressDo({ guerrero.mover(arriba) })
        keyboard.down().onPressDo({ guerrero.mover(abajo) })

        keyboard.space().onPressDo({ guerrero.atacar() })
    }
}