pico-8 cartridge // http://www.pico-8.com
version 16
__lua__

function _init()
  px = 64
  py = 100

  bullets = {}
  enemies = {}
  etimer = 0

  boss = nil
  boss_bullets = {}
  clear_msg_timer = 0
  boss_timer = 0  -- ボス出現までのカウンター

  lives = 3
  exploding = false
  explode_timer = 0
  explode_x = 0
  explode_y = 0
  invincible = 0

  fire_timer = 0

  stars = {}
  for i = 1, 25 do
    add(stars, {x=rnd(128), y=rnd(128), s=1+rnd(2)})
  end

  score = 0
  gameover = false

  sfx(0, 0)  -- BGMをチャンネル0でループ再生
end

function hit_player()
  if invincible > 0 then return end
  lives -= 1
  exploding = true
  explode_timer = 60
  explode_x = px
  explode_y = py
  bullets = {}
  sfx(2, 2)  -- 被弾音（チャンネル2）
end

function _update()
  if gameover then
    if btnp(4) or btnp(5) then _init() end
    return
  end

  if clear_msg_timer > 0 then clear_msg_timer -= 1 end

  if exploding then
    explode_timer -= 1
    if explode_timer <= 0 then
      exploding = false
      if lives <= 0 then
        gameover = true
        sfx(-1, 0)  -- ゲームオーバー時にBGMを止める
      else
        px = 64
        py = 100
        invincible = 90
      end
    end
    return
  end

  if invincible > 0 then invincible -= 1 end

  if btn(0) and px > 5   then px -= 1.5 end
  if btn(1) and px < 123 then px += 1.5 end
  if btn(2) and py > 5   then py -= 1.5 end
  if btn(3) and py < 123 then py += 1.5 end

  if fire_timer > 0 then fire_timer -= 1 end
  if btn(4) and fire_timer <= 0 then
    add(bullets, {x=px, y=py-6})
    fire_timer = 15
  end

  for b in all(bullets) do
    b.y -= 4
    if b.y < 0 then del(bullets, b) end
  end

  -- ボス不在のときだけタイマーを進める
  if boss == nil then boss_timer += 1 end

  -- 300回（約10秒）経ったらボス登場
  if boss_timer >= 300 and boss == nil then
    enemies = {}
    boss_timer = 0
    boss = {
      x=64, y=20,
      hp=20, maxhp=20,
      dir=1, spd=0.8,
      btimer=0
    }
  end

  if boss ~= nil then
    boss.x += boss.spd * boss.dir
    if boss.x > 110 then boss.dir = -1 end
    if boss.x < 18  then boss.dir =  1 end

    boss.btimer += 1
    if boss.btimer >= 40 then
      boss.btimer = 0
      for i = 0, 4 do
        local a = 0.19 + i * 0.03
        add(boss_bullets, {
          x=boss.x, y=boss.y+10,
          vx=cos(a)*1.5, vy=-sin(a)*1.5
        })
      end
    end

    for b in all(bullets) do
      if boss ~= nil and abs(b.x-boss.x) < 14 and abs(b.y-boss.y) < 10 then
        del(bullets, b)
        boss.hp -= 1
        sfx(1, 1)  -- ボスヒット音（チャンネル1）
        if boss.hp <= 0 then
          boss = nil
          boss_bullets = {}
          clear_msg_timer = 180
          score += 100
          boss_timer = 0  -- タイマーをリセットして次のボスまで10秒待つ
          sfx(3, 1)  -- ボスクリア音（チャンネル1）
        end
        break
      end
    end

  else
    etimer += 1
    if etimer >= 45 then
      etimer = 0
      add(enemies, {x=8+rnd(112), y=-8, s=0.8+rnd(1.2)})
    end

    for e in all(enemies) do
      e.y += e.s
      if e.y > 136 then del(enemies, e) end
      if abs(e.x-px) < 6 and abs(e.y-py) < 6 then
        hit_player()
      end
    end

    for b in all(bullets) do
      for e in all(enemies) do
        if abs(b.x-e.x) < 6 and abs(b.y-e.y) < 6 then
          del(bullets, b)
          del(enemies, e)
          score += 10
          sfx(1, 1)  -- 敵撃破音（チャンネル1）
          break
        end
      end
    end
  end

  for bb in all(boss_bullets) do
    bb.x += bb.vx
    bb.y += bb.vy
    if bb.y > 136 or bb.x < -4 or bb.x > 132 then
      del(boss_bullets, bb)
    end
    if abs(bb.x-px) < 5 and abs(bb.y-py) < 5 then
      hit_player()
    end
  end

  for s in all(stars) do
    s.y += s.s
    if s.y > 128 then
      s.y = 0
      s.x = rnd(128)
    end
  end
end

function _draw()
  cls(0)

  for s in all(stars) do
    pset(s.x, s.y, 7)
  end

  if gameover then
    print("game over!", 40, 52, 8)
    print("score:"..score, 44, 64, 7)
    print("press z to retry", 26, 80, 6)
    return
  end

  if exploding then
    local r = flr((60 - explode_timer) / 3) + 1
    local c = 7
    if explode_timer < 45 then c = 10 end
    if explode_timer < 30 then c = 9  end
    if explode_timer < 15 then c = 8  end
    circ(explode_x, explode_y, r,   c)
    circ(explode_x, explode_y, r+5, c)
  end

  if not exploding and (invincible <= 0 or invincible % 6 < 3) then
    line(px,   py-6, px-5, py+4, 12)
    line(px,   py-6, px+5, py+4, 12)
    line(px-5, py+4, px+5, py+4, 12)
    line(px-2, py+4, px,   py+8, 9)
    line(px+2, py+4, px,   py+8, 9)
  end

  for b in all(bullets) do
    line(b.x, b.y, b.x, b.y+3, 10)
  end

  for e in all(enemies) do
    circfill(e.x, e.y, 5, 8)
    circfill(e.x, e.y, 2, 7)
  end

  if boss ~= nil then
    rectfill(boss.x-14, boss.y-8,  boss.x+14, boss.y+8,  2)
    rectfill(boss.x-8,  boss.y-13, boss.x+8,  boss.y-8,  2)
    circfill(boss.x-5,  boss.y,    3, 8)
    circfill(boss.x+5,  boss.y,    3, 8)
    rectfill(44, 8, 84,                             12, 1)
    rectfill(44, 8, 44+flr(boss.hp/boss.maxhp*40), 12, 8)
    print("boss hp", 46, 14, 8)
  end

  for bb in all(boss_bullets) do
    circfill(bb.x, bb.y, 2, 10)
  end

  if clear_msg_timer > 0 then
    print("boss cleared! +100", 20, 20, 10)
  end

  for i = 1, lives do
    local lx = 126 - (i-1) * 10
    line(lx,   125, lx-3, 128, 12)
    line(lx,   125, lx+3, 128, 12)
    line(lx-3, 128, lx+3, 128, 12)
  end

  print("score:"..score, 1, 1, 7)
end

__gfx__
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
__sfx__
12001f00 24030 2b030 29030 27030 24030 2b030 2e030 2b030 24030 2b030 29030 27030 24030 2b030 2e030 2b030 24030 2b030 29030 27030 24030 2b030 2e030 2b030 24030 2b030 29030 27030 24030 2b030 2e030 2b030
04000000 37350 34340 30330 00000 00000 00000 00000 00000 00000 00000 00000 00000 00000 00000 00000 00000 00000 00000 00000 00000 00000 00000 00000 00000 00000 00000 00000 00000 00000 00000 00000 00000
07000000 2c660 2a650 28640 26630 24620 22610 20600 1e590 00000 00000 00000 00000 00000 00000 00000 00000 00000 00000 00000 00000 00000 00000 00000 00000 00000 00000 00000 00000 00000 00000 00000 00000
0a000000 24550 28550 2b550 30560 30550 2b540 28530 24520 00000 00000 00000 00000 00000 00000 00000 00000 00000 00000 00000 00000 00000 00000 00000 00000 00000 00000 00000 00000 00000 00000 00000 00000
