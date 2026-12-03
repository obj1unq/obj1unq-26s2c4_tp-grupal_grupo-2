import mapa.*

import wollok.game.*
import inicializador.*
import personajes.*
import musica.*
import administradorNiveles.*
import cosasEntorno.*
import vida.*


// --------------------------------
// ELEMENTOS VISUALES
// --------------------------------




class Menu {
  var property image
  var property position
}

object botonStart {

  var boton = null

  method boton(){
    return boton
  }

  method crear(){
    boton = new Menu(image = "boton_start.png", position = game.at(5, 5))
  }
}

object botonControles {

  var boton = null

  method boton(){
    return boton
  }

  method crear(){
    boton = new Menu(image = "boton_controles.png", position = game.at(5, 3))
  }
}

object fondoMenu {

  var boton = null

  method boton(){
    return boton
  }

  method crear(){
    boton = new Menu(image = "fondo_menu.png", position = game.origin())
  }
}

object pantallaControles {

  var boton = null

  method boton(){
    return boton
  }

  method crear(){
    boton = new Menu(image = "pantalla_controles.png", position = game.origin())
  }
}

object pantallaGameOver {

  var boton = null

  method boton(){
    return boton
  }

  method crear(){
    boton = new Menu(image = "pantalla_game_over.png", position = game.origin())
  }
}

object fondoNivel2 {
  var boton = null

  method boton(){
    return boton
  }

  method crear(){
    boton = new Menu(image = "fondo2.jpg", position = game.origin())
  }
}

object fondoNivel3 {
  var boton = null

  method boton(){
    return boton
  }

  method crear(){
    boton = new Menu(image = "fondo3.jpg", position = game.origin())
  }
}

object inicializarMenu{

  method iniciar(){
    botonStart.crear()
    botonControles.crear()
    fondoMenu.crear()
    pantallaControles.crear()
    pantallaGameOver.crear()
    fondoNivel2.crear()
    fondoNivel3.crear()
  }
}

// --------------------------------
// CLASE PADRE
// --------------------------------

class Pantalla {
  method mostrar()

  method ocultar()

  method confirmar()

  method volver()

  method abrirControles()

  method detectarMuerte()

  method salir() {}

  method esMenuPrincipal(){
    return false
  }
  method esControl(){
    return false
  }
  method esJuego(){
    return false
  }
  method esGameOver(){
    return false
  }
  method esSecuenciaImagen(){
    return false
  }
  method esSecuenciaImagenFinal(){
    return false
  }
}
// --------------------------------
// SECUENCIA DE IMAGENES
// --------------------------------




class SecuenciaImagen inherits Pantalla {

    var imagenInicial = 1
    const property cantImagenes
    const property musica
    const property prefijoImagen
    const property puedeAvanzarNivel
    var imagenActual = null

    override method mostrar() {
      musica.empezarMusica(1)
      self.mostrarImagen()
    }

    method mostrarImagen() {
        self.verificarImagenActual()

        const nombreImagen = prefijoImagen + imagenInicial + ".png"

        imagenActual = new Menu(image = nombreImagen, position = game.origin())

        game.addVisual(imagenActual)
    }

    method verificarImagenActual(){
      if (imagenActual != null) {
            game.removeVisual(imagenActual)
        }
    }

    override method confirmar() {
        if (imagenInicial < cantImagenes) {
            self.siguienteImagen()
        }
        else {
            self.siguienteNivel()
        }
    }

    method siguienteImagen(){
      imagenInicial += 1
      self.mostrarImagen()
    }

    method siguienteNivel() {
      imagenInicial = 1
      if (puedeAvanzarNivel) {
          administradorNiveles.avanzarNivel()
      }
      menu.cambiarPantalla(pantallasJuego.juego())
      }
    override method ocultar() {
      musica.pararMusica()

      if (imagenActual != null) {
        game.removeVisual(imagenActual)
        imagenActual = null
      }
    }

    override method volver() {}
    override method abrirControles() {}
    override method detectarMuerte() {}

    override method esSecuenciaImagen(){
      return true
  }
}

class SecuenciaImagenFinal inherits SecuenciaImagen {

  override method confirmar() {
      if (imagenInicial < cantImagenes) {
          imagenInicial += 1
          self.mostrarImagen()
      }
      else {
          musica.pararMusica()
          game.stop()
      }
  }
  override method esSecuenciaImagen(){
      return false
  }
  override method esSecuenciaImagenFinal(){
    return true
  }
}

// --------------------------------
// PANTALLA PRINCIPAL
// --------------------------------

class MenuPrincipal inherits Pantalla {

  override method mostrar() {
    game.addVisual(fondoMenu.boton())
    game.addVisual(botonStart.boton())
    game.addVisual(botonControles.boton())
  }

  override method ocultar() {
    game.removeVisual(fondoMenu.boton())
    game.removeVisual(botonStart.boton())
    game.removeVisual(botonControles.boton())
  }

  override method confirmar() {
    musicaOrcSlayer.musicaMenu().pararMusica()
    menu.cambiarPantalla(secuenciaImagenes.imagenes().get(0))
  }

  override method abrirControles() {
    menu.cambiarPantalla(pantallasJuego.controles())
  }

  override method volver() {}

  override method detectarMuerte() {}

  override method esMenuPrincipal(){
    return true
  }

}


// --------------------------------
// PANTALLA DE CONTROLES
// --------------------------------

class Control inherits Pantalla {

  override method mostrar() {
    game.addVisual(pantallaControles.boton())
  }

  override method ocultar() {
    game.removeVisual(pantallaControles.boton())
  }

  override method confirmar() {
    self.volver()
  }

  override method volver() {
    menu.cambiarPantalla(pantallasJuego.menuPrincipal())
  }

  override method abrirControles() {}

  override method detectarMuerte() {}

  override method esControl(){
    return true
  }

}


// --------------------------------
// PANTALLA DE JUEGO
// --------------------------------

class Juego inherits Pantalla {

  override method mostrar() {
    inicializador.preparar()
    administradorNiveles.nivelActual().empezarMusica(1)
    inicializador.iniciarTicks()
    menu.iniciarDeteccionGameOver()
  }

  override method ocultar() {
    administradorNiveles.nivelActual().pararMusica()
    inicializador.detenerTicks()
    menu.detenerDeteccionGameOver()
  }

  override method confirmar() {}

  override method volver() {}

  override method abrirControles() {}

  override method detectarMuerte() {
    if (personajePrincipal.estaMuerto()) {
      musicaOrcSlayer.musicaGameOver().empezarMusica(1)
      menu.cambiarPantalla(pantallasJuego.gameOver())
    }
  }

  override method esJuego(){
    return true
  }

}


// --------------------------------
// PANTALLA GAME OVER
// --------------------------------

class GameOver inherits Pantalla {

  override method mostrar() {
    game.addVisual(pantallaGameOver.boton())
  }

  override method ocultar() {
    game.removeVisual(pantallaGameOver.boton())
  }

  override method confirmar() {
    musicaOrcSlayer.musicaGameOver().pararMusica()
    inicializador.reiniciarNivelActual()
    menu.cambiarPantalla(pantallasJuego.juego())
  }

  override method volver() {}

  override method abrirControles() {}

  override method detectarMuerte() {}

  override method salir() {
    musicaOrcSlayer.musicaGameOver().pararMusica()
    game.stop()
  }

  override method esGameOver(){
    return true
  }
}


// --------------------------------
// OBJETOS CONCRETOS
// --------------------------------

object pantallasJuego {
  var pantalla = null
  const pantallas = []

  method pantallas(){
    return pantallas
  }
  method crearMenuPrincipal(){
    pantalla = new MenuPrincipal()
    pantallas.add(pantalla)
  }
  method crearControles(){
    pantalla = new Control()
    pantallas.add(pantalla)
  }
  method crearJuego(){
    pantalla = new Juego()
    pantallas.add(pantalla)
  }
  method crearGameOver(){
    pantalla = new GameOver()
    pantallas.add(pantalla)
  }
  method menuPrincipal(){
    return pantallas.find({ pantalla => pantalla.esMenuPrincipal() })
  }
  method controles(){
    return pantallas.find({ pantalla => pantalla.esControl() })
  }
  method juego(){
    return pantallas.find({ pantalla => pantalla.esJuego() })
  }
  method gameOver(){
    return pantallas.find({ pantalla => pantalla.esGameOver() })
  }
}

object inicializarPantallas {

  method iniciar(){
    pantallasJuego.crearMenuPrincipal()
    pantallasJuego.crearControles()
    pantallasJuego.crearJuego()
    pantallasJuego.crearGameOver()
  }
}


object secuenciaImagenes {

  var imagenActual = null
  const imagenes   = []

  method imagenes(){
    return imagenes
  }
  method crearImagen(cantidad, musicaImagen, prefijo, puedeAvanzar){
    imagenActual = new SecuenciaImagen(cantImagenes = cantidad, musica = musicaImagen, prefijoImagen = prefijo, puedeAvanzarNivel = puedeAvanzar)
    self.agregarSecuencia(imagenActual)
  }

  method agregarSecuencia(imagen){
    imagenes.add(imagen)
  }

  method imagenFinal(){
    return imagenes.last()
  }

  method secuenciaDeNivel(nivel){
    return imagenes.get(nivel)
  }
}

object secuenciaImagenesFinal {

  var imagenFinal = null

  method crearImagen(cantidad, musicaImagen, prefijo, puedeAvanzar){
    imagenFinal = new SecuenciaImagenFinal(cantImagenes = cantidad, musica = musicaImagen, prefijoImagen = prefijo, puedeAvanzarNivel = puedeAvanzar)
  }

  method imagenFinal(){
    return imagenFinal
  }


}

object inicializarImagenes {

  method iniciar(){
    secuenciaImagenes.crearImagen(13, musicaOrcSlayer.musicaImagen1(), "imagen_1_", false)
    secuenciaImagenes.crearImagen(13, musicaOrcSlayer.musicaImagen2(), "imagen_2_", true)
    secuenciaImagenes.crearImagen(21, musicaOrcSlayer.musicaImagen3(), "imagen_3_", true)
    secuenciaImagenesFinal.crearImagen(7, musicaOrcSlayer.musicaGanador(), "imagen_4_", false)
    secuenciaImagenes.agregarSecuencia(secuenciaImagenesFinal.imagenFinal())
  }
}


// --------------------------------
// GESTOR DE PANTALLAS
// --------------------------------

object menu {

  var pantallaActual = null
  var fondoNivelActual = null
  const detectarGameOver = game.tick(1300, { self.detectarMuerte() }, false)

  method mostrar() {
    game.width(15)
    game.height(11)
    game.cellSize(50)
    game.title("Orc Slayer")

    inicializador.inicializarElementosDelJuego()
    
    pantallaActual = pantallasJuego.menuPrincipal()

    musicaOrcSlayer.musicaMenu().empezarMusica(1)

    pantallaActual.mostrar()

    keyboard.enter().onPressDo({ self.confirmar() })
    keyboard.c().onPressDo({ self.abrirControles() })
    keyboard.m().onPressDo({ self.volver() })
    keyboard.s().onPressDo({ self.salir() })
  }

  method cambiarPantalla(nuevaPantalla) {
    pantallaActual.ocultar()
    pantallaActual = nuevaPantalla
    pantallaActual.mostrar()
  }

  method confirmar() {
    pantallaActual.confirmar()
  }

  method abrirControles() {
    pantallaActual.abrirControles()
  }

  method volver() {
    pantallaActual.volver()
  }

  method detectarMuerte() {
    pantallaActual.detectarMuerte()
  }

  method iniciarDeteccionGameOver() {
    detectarGameOver.start()
  }

  method detenerDeteccionGameOver() {
    detectarGameOver.stop()
  }
  method cambiarFondoNivel(numeroNivel) {
    if (fondoNivelActual != null) {
      game.removeVisual(fondoNivelActual)
    }
    if (numeroNivel == 2) {
      fondoNivelActual = fondoNivel2.boton()
      game.addVisual(fondoNivelActual)
    } else {
      fondoNivelActual = fondoNivel3.boton()
      game.addVisual(fondoNivelActual)
      }
    }
  
  method salir(){
    pantallaActual.salir()
  }
}
