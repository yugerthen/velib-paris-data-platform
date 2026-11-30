select
    station_id,
    code_station,
    nom_station,
    latitude,
    longitude,
    capacite,
    -- Au nord de l'Hôtel de Ville : zone Nord, sinon zone Sud
    case when latitude >= 48.8566 then 'Nord' else 'Sud' end as zone
from {{ source('silver', 'stations') }}