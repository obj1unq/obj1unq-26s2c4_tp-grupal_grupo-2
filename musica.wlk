class Musica {
    const archivo
    var musica = null

    method empezarMusica(volumen) {
        self.pararMusica()
        musica = game.sound(archivo)
        musica.play()
        self.configurar(volumen)
    }

    method configurar(volumen) {
        musica.volume(volumen)
    }

    method pararMusica() {
        if (musica != null) {
            musica.stop()
            musica = null
        }
    }
}

class MusicaMenu inherits Musica {
    override method configurar(volumen) {
        super(volumen)
        musica.shouldLoop(true)
    }
}

class MusicaImagen inherits MusicaMenu {}

class MusicaNivel inherits MusicaMenu {}

object musicaOrcSlayer {
    const property musicaMenu     = new MusicaMenu(archivo = "menu.mp3")
    const property musicaNivel1   = new MusicaNivel(archivo = "mapa1.mp3")
    const property musicaImagen1  = new MusicaImagen(archivo = "musica_imagen_1.mp3")
    const property musicaNivel2   = new MusicaNivel(archivo = "mapa2.mp3")
    const property musicaImagen2  = new MusicaImagen(archivo = "musica_imagen_2.mp3")
    const property musicaNivel3   = new MusicaNivel(archivo = "mapa3.mp3")
    const property musicaImagen3  = new MusicaImagen(archivo = "musica_imagen_3.mp3")
    const property musicaGameOver = new Musica(archivo = "game_over.mp3")
    const property subidaDeNivel  = new Musica(archivo = "subida_nivel.mp3")
    const property musicaGanador  = new MusicaImagen(archivo = "musica_imagen_ganador.mp3")
    const property musicaTeleport = new Musica(archivo = "sonido_teleport.mp3")
    const property musicaEspadaHeroe = new Musica(archivo = "sonido_ataque_heroe.mp3")
    const property musicaEspadaOrco  = new Musica(archivo = "sonido_ataque_orcos.mp3")
    const property musicaEspadaReyOrco = new Musica(archivo = "sonido_ataque_reyorco.mp3")
    const property sonidoHeroeDolor = new Musica(archivo = "sonido_heroe_dolor.mp3")
    const property sonidoMuerteOrco = new Musica(archivo = "sonido_muerte_orco.mp3")
    const property sonidoObjeto     = new Musica(archivo = "sonido_objeto.mp3")
    const property sonidoPocion     = new Musica(archivo = "sonido_pocion.mp3")
    const property sonidoCrafteo    = new Musica(archivo = "sonido_crafteo.mp3")
}

