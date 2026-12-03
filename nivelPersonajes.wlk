

class Nivel {

    var property nivel
    var property danio

    method perderEnergia(personaje){
        personaje.perderEnergia(danio)
    }
}

object nivelesHeroe {
    var nivelActual = null
    const nivelesDelHeroe = []

    method nivelesDelHeroe(){
        return nivelesDelHeroe
    }

    method crearNivel(_nivel, _danio){
        nivelActual = new Nivel(nivel = _nivel, danio = _danio)
        self.agregarNivel(nivelActual)
    }

    method agregarNivel(nivel){
        nivelesDelHeroe.add(nivel)
    }

    method borrar(){
        nivelesDelHeroe.remove(nivelesDelHeroe.first())
    }

    method nivel(){
        return nivelesDelHeroe.first()
    }
}

object crearNivelesHeroe {

    method crearNiveles(){
        (1..3).forEach({ i => nivelesHeroe.crearNivel(i, i+1)})
    }
}

object instanciarNivelesOrcos {

    method crearNiveles(){
        (1..2).forEach({ i => nivelesOrcos.crearNivel(i, i)})
    }
}

object nivelesOrcos {
    var nivelActual = null
    const nivelesDelOrco = []

    method nivelesDelOrco(){
        return nivelesDelOrco
    }

    method crearNivel(_nivel, _danio){
        nivelActual = new Nivel(nivel = _nivel, danio = _danio)
        nivelesDelOrco.add(nivelActual)
    }

    method borrar(){
        nivelesDelOrco.remove(nivelesDelOrco.first())
    }

    method nivelActual(){
        return nivelesDelOrco.first()
    }
}

object nivelJefe {
    var nivel = null

    method crearNivel(){
        nivel = new Nivel(nivel = 3, danio = 3)
    }

    method nivel(){
        return nivel
    }
}

