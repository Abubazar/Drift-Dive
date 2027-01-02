Hello. this is a project i sadly could not flesh out as much as i wanted cause I'm running out of time on hackclub.
This was such a fun but very hard project. It's my first time making a racing game and it was honestly really complex. I had issues using the generic VehicleBody3d on Godot because it was a bit hard to setup and also it doesn't support drifting the way i want.
I experimented with alot of methods to make the car system i want and it was very frustrating. I tried using character body as well as rigidbody but it was really messy with the raycasts and i could'nt quite follow the tutorial. Also experimented with my own version.
I ended up using a cuboid, without wheel collision or anything. Yeah, the car is basic just a cuboid sliding through the map.
<img width="1920" height="1080" alt="Screenshot (210)" src="https://github.com/user-attachments/assets/60423ee2-d1df-4a28-a4b1-c14c96a41be6" />
After i settled on a simple design, I added power ups. 3 to be specific.
<img width="1920" height="1080" alt="Screenshot (209)" src="https://github.com/user-attachments/assets/020128ed-a211-46b1-b49a-894b162d0016" />
Speed, Land mine and Missile. The ai system was also a hassle. but basicaly it follows the path3D of the road, and then checks its front, left and right for avoidingn obstacles. and also checks its back, so if it has a land mine equipped, it releases it at its enemy behind.
The map was also kinda hard cause the cars are cuboids so ant slight shift in the terrain shape could send it flying. And it was hard finding a suitable workflow for making maps effectively on blender.
I settled for a grid map created by Kenny Assets. Fast forward and I also got sky maps from Kenny Assets too. the added menu that's pretty much it.
<img width="1920" height="1080" alt="Screenshot (208)" src="https://github.com/user-attachments/assets/9899a02c-9c3b-476c-afd3-172d266f22f5" />
<img width="1166" height="729" alt="Screenshot 2027-01-01 074349" src="https://github.com/user-attachments/assets/5bdccd74-724b-4fef-a96b-30d20f6a4c03" />
<img width="1165" height="725" alt="Screenshot 2027-01-01 074502" src="https://github.com/user-attachments/assets/1b3fac2a-15da-47c9-8031-2f6a5aa30928" />

Assets used in this project:
[Kenny Assets](https://kenney.nl/assets)


To play the game, head over to: [Drift Dive](https://abubazar.itch.io/drift-dive)
