--!strict
-- La pelea: la araña marca dónde cae, salta, queda mareada y ahí se la embiste.
-- Los pares { primero, último } se interpolan según los golpes que ya recibió.

local Boss = {}

Boss.hits = 5
-- Distancia desde la que se prepara; si no llega, salta igual tras este tiempo.
Boss.leapRange = 34
Boss.chaseSeconds = 1.6
Boss.windupSeconds = { 0.8, 0.45 }
Boss.leapSeconds = 0.45
Boss.landingRadius = 17
Boss.landingDamage = 22
Boss.stunSeconds = { 2.8, 1.9 }
-- Respiro tras un golpe: no ataca ni lastima.
Boss.recoilSeconds = 1.1
-- Margen extra para acertar la embestida.
Boss.hitReach = 4
-- Un salto más antes de marearse cada tantos golpes.
Boss.hitsPerExtraLeap = 2
Boss.summon = { speciesId = "spiderling", count = 2, everySeconds = 9 }

return Boss
