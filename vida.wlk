import personajes.*
import cosasEntorno.*
import mapa.*
import game.*
import musica.*

class Corazon {
    const property position
    const indice

    method image() {
        if (personajePrincipal.vida() >= indice) {
            return "corazon_lleno_transparente.png"
        }
        return "corazon_vacio.png"
    }

    method esAtravesable() { 
        return false 
    }
    method chocar(personaje) {

    }
}

class Energia inherits Imagen{

    override method esAtravesable(){
        return true
    }

    override method chocar(personaje){
        personaje.aumentarSalud(self)
    }

    method energia()

    method remover(){
        game.removeVisual(self)
    }

    method aumentar(personaje) {
    if (personaje.puedeAumentar()) {
        const espacioDisponible = personaje.restaDeSalud()
        const energiaAplicada = (self.energia()).min(espacioDisponible)
        personaje.sumarVida(energiaAplicada)
        self.remover()
        }
    }
    
    override method puedeInteractuar(personaje) {
        return personaje.puedeAumentar()
    }
}

class Manzana inherits Energia {
    override method energia() {
        return 1
    }

    override method remover() {
        super()
        generadorDeManzanas.generador().eliminar(self)
    }

    override method aumentar(personaje){
        super(personaje)
        musicaOrcSlayer.sonidoObjeto().empezarMusica(1)
    }
}

class PocionGrande inherits Energia {
    override method energia(){
        return 3
    }
    override method remover() {
        super()
        generadorDePociones.generador().eliminar(self)
    }

    override method aumentar(personaje){
        super(personaje)
        musicaOrcSlayer.sonidoPocion().empezarMusica(1)
    }
}

class PocionChica inherits PocionGrande {
    override method energia(){
        return super() - 1
    }
}

class Generador {

    method generar(cantidad, personaje){}

    method moverEnemigos(){}

    method avanzarAnimacionesEnemigos(){}

    method fijarEnemigo(heroe, casillero){}

    method eliminar(enemigo){}

    method puedeAvanzarNivel(){}

    method terminoNivel(){}

    method reiniciar(){}

    method crearIndicadores(){}

    method eliminarIndicadores(){}
}

class GeneradorManzana inherits Generador {
    const manzanas = #{}
    const capacidad

    override method generar(cantidad, personaje) {
        if (manzanas.size() < capacidad) {
            const posicion = pv.posicionRandom()
            const manzana = new Manzana(
                image = "manzana.png",
                position = posicion
            )

            manzanas.add(manzana)
            game.addVisual(manzana)
        }
    }

    override method eliminar(manzana) {
        manzanas.remove(manzana)
    }

    override method reiniciar() {
        manzanas.forEach({ manzana =>
            game.removeVisual(manzana)
        })
        manzanas.clear()
    }
}

class GeneradorPocion inherits Generador {
    var fabricaActual = null
    var aparicion = 5
    const pociones = [fabricaPocionChica, fabricaPocionGrande]
    const pocionesGeneradas = []

    override method generar(cantidadDeMuertes, personaje) {
        if (cantidadDeMuertes == aparicion) {
            fabricaActual = pociones.anyOne()
            pocionesGeneradas.add(fabricaActual.generar(personaje.position()))
            aparicion += 5
        }
    }

    override method reiniciar() {
        pocionesGeneradas.forEach({ pocion =>
            game.removeVisual(pocion)
        })
        pocionesGeneradas.clear()
        aparicion = 5
    }
}


object fabricaPocionChica {

    var pocionChicaActual = null

    method generar(_position) {
        pocionChicaActual = new PocionChica(image = "pocion_1.png", position = _position)
        game.addVisual(pocionChicaActual)
        return pocionChicaActual
    }
}

object fabricaPocionGrande {

    var pocionGrandeActual = null

    method generar(_position) {
        pocionGrandeActual = new PocionGrande(image = "pocion_2.png", position = _position)
        game.addVisual(pocionGrandeActual)
        return pocionGrandeActual
    }
}

//var generadorDeManzanas = new GeneradorManzana(capacidad = 3)
//var generadorDePociones = new GeneradorPocion()

object generadorDeManzanas{

    var generador = null

    method crearGenerador(){
        generador = new GeneradorManzana(capacidad = 3)
    }

    method generador(){
        return generador
    }

    method generar(cantidad, personaje){
        return generador.generar(cantidad, personaje)
    }

    method reiniciar(){
        generador.reiniciar()
    }
}

object generadorDePociones {

    var generador = null

    method crearGenerador(){
        generador = new GeneradorPocion()
    }

    method generador(){
        return generador
    }

    method generar(cantidad, enemigo){
        generador.generar(cantidad, enemigo)
    }
    method reiniciar(){
        generador.reiniciar()
    }
}

object iniciarGeneradoresDeVida {
    method iniciar(){
        generadorDeManzanas.crearGenerador()
        generadorDePociones.crearGenerador()
        generadorCrafteo.crearGenerador()
    }
}