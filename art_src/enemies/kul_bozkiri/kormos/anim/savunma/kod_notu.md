# Savunan Körmös: tek poz (24 Aralık 2026, kredisiz)
- **Katmanlar, arkadan öne:** `body, cloth, iron, head, weapon, hands` (.png). 539×411, sola bakar, oyunun renklerinde. `gri/` boyasız kaynak. `onizleme.png` yalnız bakmak için, oyuna konmaz.
- **Kök (ayak arası, yer):** (266, 371). Yani `centered = false`, `offset = (-266, -371)`, ölçek ötekiler gibi 0,125; savunanın %10 büyütmesi oyunda.
- **Omuz demiri** `iron.png`: yanınca yalnız bu katman boyanır (kanıtta Kül Domuzu hesabı, ısı 0,65). Kırılınca gizlenebilir; altında çıplak omuz var.
- **Göz ışığı yok:** turkuaz yalnız saldırı hazırlığında.
- **Eksik:** `burn_spots.tres` bu pozu bilmiyor. Öteki sayfalarda (bekleme, yürüyüş, vuruş) demir ayrı değil; orada da yanacaksa kare kare maske gerekir.
- **Bıçak yukarı bakar**, ayaktaki duruştan ayrılsın diye; ayakta ve vuruşta aşağı/öne bakıyor, geçişte balta bir karede döner.
- Yeniden kurma: `tools/kormos_savunma.py kormos/anim/savunma/gri`, sonra `tools/kormos_savunma_kanit.py`. Oyunda denenmedi.
