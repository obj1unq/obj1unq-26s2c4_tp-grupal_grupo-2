import vida.*
import administradorNiveles.*
import musica.*
import personajes.*
import mapa.*

class Imagen {
    var property image    = null
    var position = null

    method position(){
        return position
    }
    method position(_position){
        position = _position
    }
    method esAtravesable() {
        return false
    }

    method chocar(personaje){}

    method puedeInteractuar(personaje) {
        return true
    }

    method puedeAgarrar(personaje){
        return self.puedeInteractuar(personaje) && self.esAtravesable()
    }

}   

class Pino inherits Imagen {

    override method esAtravesable(){
        return false 
    }
}

class Piedra inherits Imagen {}

class Logo inherits Imagen {}

class Fogata inherits Imagen {}

class Choza inherits Imagen {}



class Inventario inherits Imagen {}


class GeneradorCraft inherits Generador {
    var aparicion = 2
    var indiceElemento = 0

    override method generar(cantidadDeMuertes, personaje) {
        const elementos = administradorNiveles.nivelActual().elementosDeTransformacion()

        if (aparicion == cantidadDeMuertes &&
            indiceElemento < elementos.size()) {

            elementos.get(indiceElemento).generarEn(personaje.position())

            aparicion += 2
            indiceElemento += 1
        }
    }

    override method reiniciar() {
        if (personajePrincipal.nivelActual() == administradorNiveles.numeroNivelActual()) {
            self.reiniciarProgreso()
        }
    }

    method reiniciarProgreso() {
        aparicion = 2
        indiceElemento = 0
    }
}

object generadorCrafteo {

    var generador = null

    method generador(){
        return generador
    }
    method crearGenerador(){
        generador = new GeneradorCraft()
    }
    method generar(cantidad, enemigo){
        generador.generar(cantidad, enemigo)
    }
    method reiniciar(){
        generador.reiniciar()
    }
    method reiniciarProgreso(){
        generador.reiniciarProgreso()
    }
}



class ElementoCraft inherits Imagen{

    var property imagenInventario

    override method esAtravesable(){
        return true
    }

    override method puedeInteractuar(personaje) {
        return inventarios.hayEspacio()
    }

    override method chocar(personaje){
        inventarios.agregarElementoCraft(self, personaje)
        game.removeVisual(self)
    }

    method generarEn(posicion){
        position = posicion
        game.addVisual(self)
    }
}

object elementosPrimerNivel {
    
    var elementoActual = null
    const elementos    = []


    method generarElemento(imagen){
        elementoActual = new ElementoCraft(imagenInventario = imagen + ".png", image = imagen + "_" + 1 + ".png")
        self.agregarElemento(elementoActual)
    }

    method agregarElemento(elemento){
        elementos.add(elemento)
    }

    method borrar(){
        elementos.forEach({ elemento => elementos.remove(elemento) })
    }

    method elementos(){
        return elementos
    }

}

object elementosSegundoNivel {
    
    var elementoActual = null
    const elementos    = []


    method generarElemento(imagen){
        elementoActual = new ElementoCraft(imagenInventario = imagen + ".png", image = imagen + "_" + 2 + ".png")
        self.agregarElemento(elementoActual)
    }

    method agregarElemento(elemento){
        elementos.add(elemento)
    }

    method borrar(){
        elementos.forEach({ elemento => elementos.remove(elemento) })
    }

    method elementos(){
        return elementos
    }

}

object inicializarElementos {

    method iniciar(){
        elementosPrimerNivel.generarElemento("invBotas2")
        elementosPrimerNivel.generarElemento("invCollar2")
        elementosPrimerNivel.generarElemento("invEspada2")
        elementosPrimerNivel.generarElemento("invLingote2")
        elementosSegundoNivel.generarElemento("invBotas3")
        elementosSegundoNivel.generarElemento("invArmadura3")
        elementosSegundoNivel.generarElemento("invEspada3")
        elementosSegundoNivel.generarElemento("invLingote3")
    }
}

class CasilleroInventario {
    var estaOcupado = false
    var posicion = null
    var visual = null

    method ocupado(elemento) {
        game.removeVisual(visual)
        visual = new Inventario(
            image = elemento.imagenInventario(),
            position = posicion
        )
        game.addVisual(visual)
        estaOcupado = true
    }

    method desocupar() {
        game.removeVisual(visual)
        visual = new Inventario(image = "inv.png", position = posicion)
        game.addVisual(visual)
        estaOcupado = false
    }

    method reiniciar() {
        game.removeVisual(visual)
        visual = null
        estaOcupado = false
    }

    method estaOcupado() {
        return estaOcupado
    }

    method crearVisual(position) {
        posicion = position
        visual = new Inventario(image = "inv.png", position = position)
        return visual
    }
}

object inventarios {

    method agregarElementoCraft(elemento, personaje) {
        if (self.hayEspacio()) {
            const inventarioLibre = ii.inventarios().find({ casillero =>
                not casillero.estaOcupado()
            })
            inventarioLibre.ocupado(elemento)
            musicaOrcSlayer.sonidoCrafteo().empezarMusica(1)
            personaje.agregarElementoCraft(elemento)
        }
    }

    method hayEspacio() {
        return ii.inventarios().any({ casillero =>
            not casillero.estaOcupado()
        })
    }

    method desocuparTodos() {
        ii.inventarios().forEach({ casillero =>
            casillero.desocupar()
        })
    }

    method reiniciar() {
        ii.inventarios().forEach({ casillero =>
            casillero.reiniciar()
        })
    }
}