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
        { personajePrincipal.estado().avanzarFrame(personajePrincipal.heroe()) },
        false
    )

    const aparicionEnemigos = game.tick(5000,{ administradorNiveles.generarEnemigosActuales()},false)

    const animacionEnemigos = game.tick(100,{administradorNiveles.avanzarAnimacionesEnemigos()},false)

    const movimientoEnemigos = game.tick(1500,{administradorNiveles.moverEnemigos()},false)


    const manzanasAleatorias = game.tick(
        18000,
        {
            if (administradorNiveles.numeroNivelActual() < 3) {
                generadorDeManzanas.generar(0, personajePrincipal.heroe())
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
            secuenciaPendiente = secuenciaImagenes.imagenFinal()
            verificarCambioNivel.stop()
            transicion.start()
        }
        else if (administradorNiveles.esSiguienteNivel()) {
            secuenciaPendiente = secuenciaImagenes.secuenciaDeNivel(administradorNiveles.numeroNivelActual())
            verificarCambioNivel.stop()
            transicion.start()
            }
    }

    method reiniciarNivelActual() {
        administradorNiveles.nivelActual().borrarMapa()
        administradorNiveles.reiniciarGeneradorActual()
        inventarios.reiniciar()
        generadorDeManzanas.reiniciar()
        generadorDePociones.reiniciar()
        generadorCrafteo.reiniciar()
        personajePrincipal.reiniciar()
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
        keyboard.e().onPressDo({ personajePrincipal.interactuar() })
        keyboard.t().onPressDo({ personajePrincipal.transformar() })

        keyboard.left().onPressDo({ personajePrincipal.mover(izquierda) })
        keyboard.right().onPressDo({ personajePrincipal.mover(derecha) })
        keyboard.up().onPressDo({ personajePrincipal.mover(arriba) })
        keyboard.down().onPressDo({ personajePrincipal.mover(abajo) })

        keyboard.space().onPressDo({ personajePrincipal.atacar() })
    }

    method inicializarElementosDelJuego(){
        self.configurarControles()
        inicializarPantallas.iniciar()
        inicializarMenu.iniciar()
        inicializarImagenes.iniciar()
        inicializarElementos.iniciar()
        inicializarPersonajes.iniciar()
        iniciarGeneradores.iniciar()
        iniciarGeneradoresDeVida.iniciar()
        inicializarMapas.iniciar()
    }
}