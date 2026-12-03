import personajes.*
import cosasEntorno.*
import direcciones.*
import vida.*
import menu.*
import musica.*
import administradorNiveles.*


class Nivel {
    const property mapa
    const property fondo
    const property musica
    const property elementosDeTransformacion
    const generadorEnemigos 
    var visuals = []

    method empezarMusica(volumen) {
        musica.empezarMusica(1)
    }

    method pararMusica() {
        musica.pararMusica()
    }

    method construirVisuals() {
        visuals = []
        pv.reiniciar()
        cc.reiniciar()

        (0..self.alto()-1).forEach({ y =>
            self.construirFila(mapa.get(y), y)
        })
    }

    method construirFila(fila, y) {
        (0..self.ancho()-1).forEach({ x =>
            const visual = fila.get(x).crearVisual(game.at(x, y))

            if (visual != null) {
                visuals.add(visual)
            }
        })
    }

    method dibujarMapa() {
        self.construirVisuals()

        game.addVisual(fondo)
        visuals.forEach({ visual => game.addVisual(visual) })

        cc.completarCorazones(personajePrincipal.maxSaludDeNivel())

        gg.redibujar()
        generadorEnemigos.crearIndicadores()
    }

    method ancho() {
        return mapa.anyOne().size()
    }

    method alto() {
        return mapa.size()
    }

    method borrarMapa() {
        game.removeVisual(fondo)

        visuals.forEach({ visual => game.removeVisual(visual)})

        generadorEnemigos.eliminarIndicadores()
    }

    method generarEnemigos() {
        generadorEnemigos.generar(0, personajePrincipal.heroe())
    }

    method avanzarAnimacionesEnemigos() {
        generadorEnemigos.avanzarAnimacionesEnemigos()
    }

    method moverEnemigos() {
        generadorEnemigos.moverEnemigos()
    }

    method esSiguienteNivel() {
        return administradorNiveles.haySiguienteNivel() &&
            generadorEnemigos.puedeAvanzarNivel()
    }
    method reiniciarGeneradorActual(){
        generadorEnemigos.reiniciar()
    }
    method eliminar(personaje) {
        generadorEnemigos.eliminar(personaje)
    }
    method fijarEnemigo(heroe, casillero) {
        generadorEnemigos.fijarEnemigo(heroe, casillero)
    }
    method terminoNivel() {
        return generadorEnemigos.terminoNivel()
    }
    method reiniciarGenerador() {
        generadorEnemigos.reiniciar()
    }
}



object aa {
    method crearVisual(position) {
        return new Pino(image = "pino.png", position = position)
    }
}

object __ {
    method crearVisual(position) {
        return null
    }
}

object gg {
    method crearVisual(position) {
        personajePrincipal.heroe().position(position)
        return null
    }

    method redibujar() {
        personajePrincipal.redibujar()
    }
}

object p1 {
    method crearVisual(position) {
        return new Piedra(image = "roca1_1.png", position = position)
    }
}

object p2 {
    method crearVisual(position) {
        return new Piedra(image = "roca1_2.png", position = position)
    }
}

object p3 {
    method crearVisual(position) {
        return new Piedra(image = "roca1_3.png", position = position)
    }
}

object p4 {
    method crearVisual(position) {
        return new Piedra(image = "roca3_1.png", position = position)
    }
}

object p5 {
    method crearVisual(position) {
        return new Piedra(image = "roca3_2.png", position = position)
    }
}

object p6 {
    method crearVisual(position) {
        return new Piedra(image = "roca3_3.png", position = position)
    }
}

object p7 {
    method crearVisual(position) {
        return new Piedra(image = "roca2_1.png", position = position)
    }
}

object p8 {
    method crearVisual(position) {
        return new Piedra(image = "roca2_2.png", position = position)
    }
}

object p9 {
    method crearVisual(position) {
        return new Piedra(image = "roca2_3.png", position = position)
    }
}

object ll {
    method crearVisual(position) {
        return new Logo(image = "personaje.png", position = position)
    }
}

object cc {
    var indice = 0
    var proximaPosicion = 7
    const corazonesExtra = []

    method crearVisual(position) {
        indice += 1
        proximaPosicion = position.x() + 1

        return new Corazon(position = position, indice = indice)
    }

    method agregarCorazon() {
        indice += 1

        const corazon = new Corazon(
            position = game.at(proximaPosicion, 0),
            indice = indice
        )

        corazonesExtra.add(corazon)
        game.addVisual(corazon)

        proximaPosicion += 1
    }

    method completarCorazones(cantidadMaxima) {
        if (indice < cantidadMaxima) {
            (1..(cantidadMaxima - indice)).forEach({ _ => self.agregarCorazon()})
        }
    }

    method reiniciar() {
        corazonesExtra.forEach({ corazon =>
            game.removeVisual(corazon)
        })

        corazonesExtra.clear()
        indice = 0
        proximaPosicion = 7
    }
}

object pv {
    const posiciones = #{}

    method crearVisual(position) {
        posiciones.add(position)
        return null
    }

    method posiciones() {
        return posiciones
    }

    method posicionRandom() {
        return posiciones.anyOne()
    }

    method reiniciar() {
        posiciones.clear()
    }
}

object at {
    method crearVisual(position) {
        return new Pino(image = "pino2.png", position = position)
    }
}

object jb {
    method crearVisual(position) {
        jefeOrco.jefe().position(position)
        iniciarJefe.generar(0, personajePrincipal.heroe())
        return jefeOrco.jefe()
    }
}  

object an {
    method crearVisual(position) {
        return new Pino(image = "pino3.png", position = position)
    }
}

object cj {
    method crearVisual(position) {
        return new Choza(image = "chozaJefe.png", position = position)
    }
}

object fj {
    method crearVisual(position) {
        return new Fogata(image = "fogata.png", position = position)
    }
}

object ii {

    var inventarioActual = null
    const inventarios    = []

    method crearVisual(position) {
        inventarioActual = new CasilleroInventario(posicion = position)
        inventarios.add(inventarioActual)
        return inventarioActual.crearVisual(position)
    }
    method inventarios(){
        return inventarios
    }
}

object mapas {

    var nivelActual = null
    const mapasCreados = []

    method mapasCreados(){
        return mapasCreados
    }

    method crearMapa(_mapa, _fondo, _musica, _elementosDeTransformacion, _generadorEnemigos){
        nivelActual = new Nivel(mapa = _mapa, fondo = _fondo, musica = _musica, elementosDeTransformacion = _elementosDeTransformacion, generadorEnemigos = _generadorEnemigos)
        self.agregarMapa(nivelActual)
    }

    method agregarMapa(mapa){
        mapasCreados.add(mapa)
    }
}


object inicializarMapas{
    method iniciar(){
        mapas.crearMapa([
        [aa,aa,aa,aa,aa,aa,aa,aa,aa,aa,aa,aa,aa,aa,aa],
        [aa,pv,pv,pv,pv,pv,pv,pv,pv,pv,pv,pv,pv,pv,aa],
        [aa,pv,p2,__,__,p3,__,__,__,aa,__,__,p1,pv,aa],
        [aa,pv,__,__,__,__,__,p2,__,__,__,__,__,pv,aa],
        [aa,pv,p3,__,__,gg,__,__,__,__,__,aa,__,pv,aa],
        [aa,pv,__,__,aa,__,__,__,__,__,__,__,__,pv,aa],
        [aa,pv,__,__,__,__,__,__,__,aa,__,__,p2,pv,aa],
        [aa,pv,p1,__,__,__,__,p1,__,__,aa,__,__,pv,aa],
        [aa,pv,pv,pv,pv,pv,pv,pv,pv,pv,pv,pv,pv,pv,aa],
        [aa,aa,aa,aa,aa,aa,aa,aa,aa,aa,aa,aa,aa,aa,aa],
        [ll,cc,cc,cc,cc,cc,cc,__,__,__,__,ii,ii,ii,ii]
    ].reverse(), new Menu(image = "fondo1.jpg", position = game.origin()), musicaOrcSlayer.musicaNivel1(), elementosPrimerNivel.elementos(), generadoresEnemigos.generadores().get(0))
        mapas.crearMapa([
        [at,at,at,at,at,at,at,at,at,at,at,at,at,at,at],
        [at,pv,pv,pv,pv,pv,pv,pv,pv,pv,pv,pv,pv,pv,at],
        [at,pv,p4,__,__,pv,__,__,p5,pv,__,__,p6,pv,at],
        [at,pv,__,__,pv,pv,__,pv,__,__,pv,__,__,pv,at],
        [at,pv,p5,__,__,gg,__,p4,__,pv,__,__,p6,pv,at],
        [at,pv,__,pv,__,__,pv,__,__,__,__,pv,__,pv,at],
        [at,pv,__,__,p6,pv,__,__,p5,__,__,__,__,pv,at],
        [at,pv,p4,__,__,__,pv,__,__,pv,p6,__,__,pv,at],
        [at,pv,pv,pv,pv,pv,pv,pv,pv,pv,pv,pv,pv,pv,at],
        [at,at,at,at,at,at,at,at,at,at,at,at,at,at,at],
        [ll,cc,cc,cc,cc,cc,cc,cc,cc,__,__,ii,ii,ii,ii]
    ].reverse(), new Menu(image = "fondo2.jpg", position = game.origin()), musicaOrcSlayer.musicaNivel2(), elementosSegundoNivel.elementos(), generadoresEnemigos.generadores().get(1))
        mapas.crearMapa([
        [an,an,__,__,__,__,__,__,__,__,__,__,an,an,an],
        [an,__,p8,__,__,__,__,__,__,pv,__,__,__,__,an],
        [an,pv,__,__,__,__,cj,__,__,__,__,p7,__,__,an],
        [an,__,__,__,__,fj,pv,jb,__,__,__,__,__,__,an],
        [an,__,__,p7,__,__,__,__,__,pv,__,__,__,pv,an],
        [an,__,__,__,__,__,__,__,__,__,__,__,__,__,an],
        [an,pv,__,__,__,__,pv,__,__,__,__,p9,__,__,an],
        [an,__,__,p9,__,__,__,__,__,pv,__,__,__,__,an],
        [an,__,__,__,__,__,__,__,__,__,__,__,p7,__,an],
        [an,__,__,pv,__,__,p8,gg,p8,__,__,__,__,pv,an],
        [ll,cc,cc,cc,cc,cc,cc,cc,cc,cc,cc,ii,ii,ii,ii]
    ].reverse(), new Menu(image = "fondo3.jpg", position = game.origin()), musicaOrcSlayer.musicaNivel3(), [], iniciarJefe.generador())
    }
}