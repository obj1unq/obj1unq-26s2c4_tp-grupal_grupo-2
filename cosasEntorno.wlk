import vida.*
import administradorNiveles.*
import musica.*
import personajes.*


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
        if (guerrero.nivelActual() == administradorNiveles.numeroNivelActual()) {
            self.reiniciarProgreso()
        }
    }

    method reiniciarProgreso() {
        aparicion = 2
        indiceElemento = 0
    }
}

var generadorCrafteo = new GeneradorCraft()

const espada2 = new ElementoCraft(imagenInventario = "invEspada2.png", image = "espada_lvl2.png")
const collar2 = new ElementoCraft(imagenInventario = "invCollar2.png", image = "collar_lvl2.png")
const botas2 = new ElementoCraft(imagenInventario = "invBotas2.png", image = "botas_lvl2.png")
const lingote2 = new ElementoCraft(imagenInventario = "invLingote2.png", image = "lingote_lvl2.png")

const espada3 = new ElementoCraft(imagenInventario = "invEspada3.png", image = "espada_lvl3.png")
const armadura3 = new ElementoCraft(imagenInventario = "invArmadura3.png", image = "armadura_lvl3.png")
const botas3 = new ElementoCraft(imagenInventario = "invBotas3.png", image = "botas_lvl3.png")
const lingote3 = new ElementoCraft(imagenInventario = "invLingote3.png", image = "lingote_lvl3.png")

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
        var elementoCraf = new ElementoCraft(imagenInventario = self.imagenInventario(), image = self.image(), position = posicion)
        game.addVisual(elementoCraf)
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

var i1 = new CasilleroInventario()
var i2 = new CasilleroInventario()
var i3 = new CasilleroInventario()
var i4 = new CasilleroInventario()

object inventarios {
    const casilleros = #{i1, i2, i3, i4}

    method agregarElementoCraft(elemento, personaje) {
        if (self.hayEspacio()) {
            const inventarioLibre = casilleros.find({ casillero =>
                not casillero.estaOcupado()
            })
            inventarioLibre.ocupado(elemento)
            sonidoCrafteo.empezarMusica(1)
            personaje.agregarElementoCraft(elemento)
        }
    }

    method hayEspacio() {
        return casilleros.any({ casillero =>
            not casillero.estaOcupado()
        })
    }

    method desocuparTodos() {
        casilleros.forEach({ casillero =>
            casillero.desocupar()
        })
    }

    method reiniciar() {
        casilleros.forEach({ casillero =>
            casillero.reiniciar()
        })
    }
}