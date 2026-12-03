import direcciones.*
import estados.*
import nivelPersonajes.*
import cosasEntorno.*
import vida.*
import mapa.*
import administradorNiveles.*
import musica.*

class Personaje {

  var property position
  var property personaje
  var property nivel
  var property esAtravesable   = false
  var property estado 
  const estados
  var property direccionActual = abajo
  var vida                     = 6

  method vida() {
      return vida
  }

  method position() {
    return position
  }

  method normal(){
    return estados.normal()
  }

  method ataque(){
    return estados.ataque()
  }

  method danio(){
    return estados.danio()
  }

  method transformacion(){
    return estados.transformacion()
  }

  method muerte(){
    return estados.muerte()
  }

  method mover(direccion){
    if (estado.puedeMover()) {
      self.cambiarDireccion(direccion)
      const nuevaPosicion = direccion.siguiente(self.position())
      const objetos = game.getObjectsIn(nuevaPosicion)
      direccion.validarNuevaPosicion(self, nuevaPosicion, objetos)
    }
  }

  method image() {
    return estado.image(personaje, nivel, direccionActual.nombre())
  }

  method chocar(entidad){}

  method cambiarEstado(_estado){
    estado = _estado
    estado.reiniciarAnimacion()
  }

  method estaMuerto(){
    return vida <= 0
  }

  method validarMuerte(){
    if(self.estaMuerto()){
      self.accionar(self.muerte(), nivel)
    }
  }

  

  method vida(danio){
    vida -= danio
  }

  method perderEnergia(danio){
    self.vida(danio)
    self.validarMuerte()
  }

  method ejecutarAtaque(){}

  method cambiarDireccion(direccion){
    direccionActual = direccion
  }

  method atacar() {
    if (estado.puedeAtacar()) {
      self.accionar(self.ataque(), nivel)
      musicaOrcSlayer.musicaEspadaHeroe().empezarMusica(1)
    }
  }

  method recibirDanio() {
    self.accionar(self.danio(), nivel)
  }

  method accionar(_estado, nivelPersonaje){
    self.cambiarEstado(_estado)
    estado.ejecutar(self, nivelPersonaje)
  }

}


class Guerrero inherits Personaje {
  const elementosCrafts          = #{}
  var property maxSaludDeNivel   = 6


  method elementosCrafts(){
    return elementosCrafts
  }

  method agregarElementoCraft(elemento){
    elementosCrafts.add(elemento)
  }

  method sumarVida(_vida){
    vida += _vida
  }
  
  method fijarEnemigo(enemigo, casillero) {
    if (enemigo.position() == casillero) {
        enemigo.recibirDanio()
        nivel.perderEnergia(enemigo)
    }
  }

  method validarEnemigo() {
    const casilleroAtaque = direccionActual.siguiente(position)
    administradorNiveles.fijarEnemigo(self, casilleroAtaque)
  }

  override method ejecutarAtaque() {
    self.validarEnemigo()
  }

  //Interactua con objetos en la misma posicion que el personaje guerrero
  
  method interactuar() {
    const objetos = game.getObjectsIn(position)
    const objetosAtravesables = objetos.filter({ objeto => objeto.esAtravesable()})
    const objetosAgarrables = objetosAtravesables.filter({ objeto => objeto.puedeAgarrar(self)})
    self.interactuarConItems(objetosAgarrables)
  }

  method interactuarConItems(objetos) {
    if (!objetos.isEmpty()) {
        objetos.first().chocar(self)
    }
  }

  method aumentarSalud(suministroDeSalud){
      suministroDeSalud.aumentar(self)
  }

  method puedeAumentar(){
    return self.vida() < self.maxSaludDeNivel()
}

  method restaDeSalud(){
    return maxSaludDeNivel - vida
  }


  method transformar() {
    if(self.sePuedeTransformar()){
      musicaOrcSlayer.subidaDeNivel().empezarMusica(1)
      self.accionar(self.transformacion(), nivel)
    }
  }

  method craftear(){
    elementosCrafts.clear()
  }

  method sePuedeTransformar(){
    return elementosCrafts.size() == 4
  }

  method subirNivel(nuevoNivel){
    nivel = nuevoNivel
    maxSaludDeNivel += 2
    vida = maxSaludDeNivel
    cc.agregarCorazon()
    cc.agregarCorazon()
  }

  method nivelActual(){
    return nivel.nivel()
  }

  method redibujar() {
    game.removeVisual(self)
    game.addVisual(self)
  }
  
  method reiniciar() {
    vida = maxSaludDeNivel
    elementosCrafts.clear()
    self.cambiarEstado(self.normal())
    direccionActual = abajo
  }
}

class Goblin inherits Personaje {

  const enemigo = personajePrincipal.heroe()

  override method mover(direccion) {
    super(direccion)
    self.atacarGuerrero()
  }

  method atacarGuerrero() {
    const casilleroAtaque = direccionActual.siguiente(position)
    self.atacarEnemigo(casilleroAtaque)
  }

  method atacarEnemigo(casillero){
    if (enemigo.position() == casillero) {
        self.atacar()
    }
  }

  override method atacar() {
    if (estado.puedeAtacar()) {
        self.accionar(self.ataque(), nivel)
        musicaOrcSlayer.musicaEspadaOrco().empezarMusica(0.25)
        musicaOrcSlayer.sonidoHeroeDolor().empezarMusica(1)
    }
  }

  override method ejecutarAtaque() {
    enemigo.recibirDanio()
    nivel.perderEnergia(enemigo)
  }

  override method validarMuerte(){
    if(self.estaMuerto()){
      self.accionar(self.muerte(), nivel)
      musicaOrcSlayer.sonidoMuerteOrco().empezarMusica(1)
    }
  }

  method perseguirGuerrero() {
    derecha.perseguirEnemigo(self, enemigo)
    izquierda.perseguirEnemigo(self, enemigo)
    arriba.perseguirEnemigo(self, enemigo)
    abajo.perseguirEnemigo(self, enemigo)
  }
}

class JefeGoblin inherits Goblin {
  var direccionTeletransporte = null
  var pasos = 0

  override method mover(direccion){
    if(self.sePuedeTeletransportar()){
      direccionTeletransporte = pv.posicionRandom()
      musicaOrcSlayer.musicaTeleport().empezarMusica(0.75)
      position = direccionTeletransporte
      pasos = 0
    }
    else{
      super(direccion)
      pasos += 1
    }
  }

  method sePuedeTeletransportar(){
    return pasos == 4
  }

    method inicializar() {
        vida = 40
    }

  override method perderEnergia(danio) {
        super(danio)
        barraVidaJefe.actualizarVida()
    }
  override method atacar() {
    if (estado.puedeAtacar()) {
        self.accionar(self.ataque(), nivel)
        musicaOrcSlayer.musicaEspadaReyOrco().empezarMusica(0.75)
        musicaOrcSlayer.sonidoHeroeDolor().empezarMusica(1)
    }
  }

  method reiniciar() {
    vida = 40
    pasos = 0
    self.cambiarEstado(self.normal())
  }
}

class SegmentoVidaJefe {
    var property position
    const property indice

    method image() {
        if (jefeOrco.vida() >= indice * 4) {
            return "segmento_vida_jefe_lleno.png"
        }
        return "segmento_vida_jefe_vacio.png"
    }

    method esAtravesable() {
        return false
    }

    method chocar(personaje) {}
}

object barraVidaJefe {
        const segmentos = #{}

        method crear() {
        segmentos.clear()

        const xInicial = 2
        const yBarra = 10

        (1..10).forEach({ indice =>
            const segmento = new SegmentoVidaJefe(
                position = game.at(xInicial + indice - 1, yBarra),
                indice = indice
            )

            segmentos.add(segmento)
            game.addVisual(segmento)
        })
    }

    method actualizarVida() {
        segmentos.forEach({ segmento =>
            game.removeVisual(segmento)
            game.addVisual(segmento)
        })
    }

    method actualizarPosicion() {
        var xInicial = jefeOrco.position().x() - 5

        if (xInicial < 0) {
            xInicial = 0
        }

        if (xInicial > 5) {
            xInicial = 5
        }

        const yBarra = jefeOrco.position().down(1).y()

        segmentos.forEach({ segmento =>
            game.removeVisual(segmento)

            segmento.position(
                game.at(xInicial + segmento.indice() - 1, yBarra)
            )

            game.addVisual(segmento)
        })
    }

    method eliminar() {
        segmentos.forEach({ segmento =>
            game.removeVisual(segmento)
        })

        segmentos.clear()
    }
}


class GeneradorGoblins inherits Generador {
  var property goblins = #{}
  var property cantidadMuertes = 0
  var cantidadEnMapa = 0
  const cantMax = 2
  const nivelActual
  const capacidadActual
  var posicionRandom = null

  override method generar(cantidad, personaje) {
      if (cantidadMuertes < capacidadActual and cantidadEnMapa < cantMax) {
          posicionRandom = pv.posicionRandom()
          const estadosGoblin = new EstadoGoblin()
          const nuevoGoblin = new Goblin(
              estados = estadosGoblin,
              estado = estadosGoblin.normal(),
              position = posicionRandom,
              personaje = "goblin",
              nivel = nivelActual
          )
          goblins.add(nuevoGoblin)
          cantidadEnMapa += 1
          game.addVisual(nuevoGoblin)
      }
  }
  override method moverEnemigos() {
      goblins.forEach({ goblin =>
          goblin.perseguirGuerrero()
      })
  }
  override method avanzarAnimacionesEnemigos() {
      goblins.forEach({ goblin =>
          goblin.estado().avanzarFrame(goblin)
      })
  }
  override method fijarEnemigo(heroe, casillero) {
      goblins.forEach({ enemigo =>
          heroe.fijarEnemigo(enemigo, casillero)
      })
  }
  override method eliminar(goblin) {
      cantidadMuertes += 1
      cantidadEnMapa -= 1
      generadorDePociones.generar(cantidadMuertes, goblin)
      generadorCrafteo.generar(cantidadMuertes, goblin)
      goblins.remove(goblin)
  }
  override method puedeAvanzarNivel() {
      return cantidadMuertes >= capacidadActual &&
          personajePrincipal.nivelActual() >= administradorNiveles.numeroNivelActual() + 1
  }
  override method terminoNivel() {
      return self.puedeAvanzarNivel()
  }
  override method reiniciar() {
      goblins.forEach({ goblin =>
          game.removeVisual(goblin)
      })
      goblins.clear()
      cantidadMuertes = 0
      cantidadEnMapa = 0
  }
}

class GeneradorJefe inherits Generador {
  const jefe
  var estaGenerado = false

  override method generar(cantidad, personaje) {
    if (not estaGenerado) {
        estaGenerado = true
        jefe.inicializar()
    }
  }
  override method moverEnemigos() {
      if (not jefe.estaMuerto()) {
          jefe.perseguirGuerrero()
      }
  }
  override method avanzarAnimacionesEnemigos() {
    jefe.estado().avanzarFrame(jefe)
  }
  override method fijarEnemigo(heroe, casillero) {
    heroe.fijarEnemigo(jefe, casillero)
  }
  
  override method puedeAvanzarNivel() {
    return jefe.estaMuerto()
  }

  override method terminoNivel() {
    return jefe.estaMuerto()
  }

  override method reiniciar() {
    game.removeVisual(jefe)
    jefe.reiniciar()
    estaGenerado = false
  }

  override method crearIndicadores() {
      barraVidaJefe.crear()
  }
  override method eliminarIndicadores() {
      barraVidaJefe.eliminar()
  }
}

object generadoresEnemigos {
  var generadorActual = null
  const generadores = []

  method generadores(){
    return generadores
  }
  
  method crearGenerador(nivel, cantidad){
    generadorActual = new GeneradorGoblins(nivelActual = nivel, capacidadActual = cantidad)
    generadores.add(generadorActual)
  }


  method borrar(){
    generadores.remove(generadores.first())
  }
}


//var generadorGoblins1 = new GeneradorGoblins(nivelActual = nivelGoblin, capacidadActual = 20)
//var generadorGoblins2 = new GeneradorGoblins(nivelActual = nivelGoblinCueva, capacidadActual = 10)
//var generadorJefe = new GeneradorJefe(jefe = jefeGoblin)

object estadosHeroe {
  var estados = null

  method estados(){
    return estados  }

  method crearEstados(){
    estados = new EstadoGuerrero()
  }
  method normal(){
    return estados.normal()
  }
}

//var estadosGuerrero = new EstadoGuerrero()

object personajePrincipal {

  var heroe = null

  method crearHeroe(){
    estadosHeroe.crearEstados()
    crearNivelesHeroe.crearNiveles()
    heroe = new Guerrero(estados = estadosHeroe.estados(), estado = estadosHeroe.normal(), position = game.origin(), personaje = "guerrero", nivel = nivelesHeroe.nivel())
  }

  method heroe(){
    return heroe
  }

  method vida(){
    return heroe.vida()
  }
  method nivelActual(){
    return heroe.nivelActual()
  }

  method estaMuerto(){
    return heroe.estaMuerto()
  }

  method maxSaludDeNivel(){
    return heroe.maxSaludDeNivel()
  }
  method estado(){
    return heroe.estado()
  }
  method reiniciar(){
    heroe.reiniciar()
  }
  method interactuar(){
    heroe.interactuar()
  }
  method transformar(){
    heroe.transformar()
  }
  method mover(direccion){
    heroe.mover(direccion)
  }
  method atacar(){
    heroe.atacar()
  }
  method redibujar(){
    heroe.redibujar()
  }
}

//var guerrero = new Guerrero(estados = estadosGuerrero, estado = estadosGuerrero.normal(), position = game.origin(), personaje = "guerrero", nivel = nivelGuerrero)

object estadosJefeGoblin {

  var estados = null

  method crearEstados(){
    estados = new EstadoJefeGoblin()
  }

  method estados() {
    return estados
  }

  method normal(){
    return estados.normal()
  }
}

object jefeOrco {

  var jefe = null

  method crearJefe(){
    estadosJefeGoblin.crearEstados()
    nivelJefe.crearNivel()
    jefe = new JefeGoblin(estados = estadosJefeGoblin.estados(), estado = estadosJefeGoblin.normal(), position = game.origin(), personaje = "goblin", nivel = nivelJefe.nivel())
  }

  method jefe(){
    return jefe
  }

  method vida(){
    return jefe.vida()
  }
  method position(){
    return jefe.position()
  }
}

object iniciarJefe {

  var generador = null

  method iniciar(){
    generador = new GeneradorJefe(jefe = jefeOrco.jefe())
  }
  method generador(){
    return generador
  }
  method generar(cantidad, personaje){
    generador.generar(cantidad, personaje)
  }
}

object inicializarPersonajes {

  method iniciar(){
    personajePrincipal.crearHeroe()
    instanciarNivelesOrcos.crearNiveles()
    jefeOrco.crearJefe()
    iniciarJefe.iniciar()
  }
}

object iniciarGeneradores {

  method iniciar(){
    generadoresEnemigos.crearGenerador(nivelesOrcos.nivelActual(), 20)
    nivelesOrcos.borrar()
    generadoresEnemigos.crearGenerador(nivelesOrcos.nivelActual(), 10)
  }
}