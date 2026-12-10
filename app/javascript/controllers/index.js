import { application } from "controllers/application"
import TabsController from "controllers/tabs_controller"
application.register("tabs", TabsController)
import AnnuaireController from "controllers/annuaire_controller"
application.register("annuaire", AnnuaireController)
import BreathingController from "controllers/breathing_controller"
application.register("breathing", BreathingController)
import BepController from "controllers/bep_controller"
application.register("bep", BepController)
import ScaleController from "controllers/scale_controller"
application.register("scale", ScaleController)
import NavController from "controllers/nav_controller"
application.register("nav", NavController)
import CarteController from "controllers/carte_controller"
application.register("carte", CarteController)
