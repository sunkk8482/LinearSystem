clear; clc;
script_dir = fileparts(mfilename('fullpath'));
model_path = fullfile(script_dir, 'vw_gti_flowalistik_v2.stl');
if ~isfile(model_path)
    error('CarProject:MissingModel', 'Place vw_gti_flowalistik_v2.stl in %s.', script_dir);
end
video_file=VideoWriter(fullfile(script_dir, 'test.avi'));
video_file.FrameRate=20;
open(video_file);
video_cleanup = onCleanup(@() close(video_file));

mesh = stlread(model_path);
if isa(mesh, 'triangulation')
    car_data = struct('faces', mesh.ConnectivityList, 'vertices', mesh.Points);
else
    car_data = mesh;
end
figure(1); clf;


car_x=car_data.vertices(:,1)';
car_y=car_data.vertices(:,2)';
car_z=car_data.vertices(:,3)';

car = [car_x;car_y;car_z;ones(1,length(car_x))];

car_yaw=90/180*pi;

R_my=[cos(pi) -sin(pi) 0 -500;
    sin(pi) cos(pi) 0 170;
    0 0 1 0;
     0 0 0 1];

R_up_road=[cos(car_yaw) sin(car_yaw) 0 400;
    -sin(car_yaw) cos(car_yaw) 0 0;
    0 0 1 0;
    0 0 0 1];

R_down_road=[cos(car_yaw) -sin(car_yaw) 0 90;
    sin(car_yaw) cos(car_yaw) 0 0;
    0 0 1 0;
    0 0 0 1];

% Four cars travel down the road and five travel up it.
cars = cell(1, 10);
for i = 1:4
    transform = R_down_road;
    transform(2, 4) = 400 + i * 200;
    cars{i} = transform * car;
end
for i = 1:5
    transform = R_up_road;
    transform(2, 4) = -i * 200;
    cars{4 + i} = transform * car;
end
cars{10} = R_my * car;


for n=0:1:300
    clf;
    R_go_right=[1 0 0 0;
        0 1 0 -10;
        0 0 1 0;
        0 0 0 1];

    R_go_left=[1 0 0 0;
        0 1 0 10;
        0 0 1 0;
        0 0 0 1];

    R_my_straight=[1 0 0 7;
        0 1 0 0;
        0 0 1 0;
        0 0 0 1];

    R_my_straight2=[1 0 0 0;
        0 1 0 -14;
        0 0 1 0;
        0 0 0 1];


    mycar_yaw=3/180*pi;

    R_my_turn=[cos(mycar_yaw) sin(mycar_yaw) 0 -3;
    -sin(mycar_yaw) cos(mycar_yaw) 0 -2;
    0 0 1 0;
    0 0 0 1];


    for i = 1:4
        cars{i} = R_go_right * cars{i};
    end
    for i = 5:9
        cars{i} = R_go_left * cars{i};
    end
    if n < 80
        cars{10} = R_my_straight * cars{10};
    end
    if n >= 160 && n <= 189
        cars{10} = R_my_turn * cars{10};
    end
    if n >= 189
        cars{10} = R_my_straight2 * cars{10};
    end
    meshes = repmat(car_data, 1, numel(cars));
    for i = 1:numel(cars)
        vertices = cars{i};
        meshes(i).vertices = vertices(1:3, :)';
    end

    subplot(2,2,1);

    axis equal; hold on;


    
    patch(meshes(1),'FaceColor','r','EdgeColor','b');
    patch(meshes(2),'FaceColor','r','EdgeColor','r');
    patch(meshes(3),'FaceColor','r','EdgeColor','r');
    patch(meshes(4),'FaceColor','r','EdgeColor','b');
    patch(meshes(5),'FaceColor','r','EdgeColor','r');
    patch(meshes(6),'FaceColor','r','EdgeColor','r');
    patch(meshes(7),'FaceColor','r','EdgeColor','b');
    patch(meshes(8),'FaceColor','r','EdgeColor','r');
    patch(meshes(9),'FaceColor','r','EdgeColor','r');

    patch(meshes(10),'FaceColor','y','EdgeColor','y');

    axis([-500 500 -500 500 0 50]);
    xlabel('x')
    x=[300 300];
    y=[-2000 600];
    x2=[-500 0];
    y2=[300 300];

    rectangle('Position',[-1000,-1000,2000,2000],'FaceColor',[0.5 0.5 0.5])

    rectangle('Position',[-700 -1000 800 1200],'FaceColor',[0 1 0],'Curvature',[0.5])
    rectangle('Position',[-700 400 800 300],'FaceColor',[0 1 0],'Curvature',[0.5 ])
    line(x,y,'Color','y','LineStyle','-','LineWidth',2)
    line(x+100,y,'Color','w','LineStyle','--','LineWidth',2)
    line(x-100,y,'Color','w','LineStyle','--','LineWidth',2)
    line(x2,y2,'Color','w','LineStyle','-','LineWidth',2)
    xlabel('x');ylabel('y');zlabel('z');
    view([-60 -60 30]);

    subplot(2,2,2);

    axis equal; hold on;
    
    patch(meshes(1),'FaceColor','k','EdgeColor','k');
    patch(meshes(2),'FaceColor','k','EdgeColor','k');
    patch(meshes(3),'FaceColor','k','EdgeColor','k');
    patch(meshes(4),'FaceColor','k','EdgeColor','k');
    patch(meshes(5),'FaceColor','k','EdgeColor','k');
    patch(meshes(6),'FaceColor','k','EdgeColor','k');
    patch(meshes(7),'FaceColor','k','EdgeColor','k');
    patch(meshes(8),'FaceColor','k','EdgeColor','k');
    patch(meshes(9),'FaceColor','k','EdgeColor','k');

    patch(meshes(10),'FaceColor','y','EdgeColor','y');

    if(n<80)
    axis([-700+(n*4) 100+(n*4) -300 600 0 50]);
    view(-90,40);
    end

    if(n>=80)&&(n<160)
        axis([-380 420 -300 600 0 50]);
        view(-90,40);
    end

    if(n>=160) && (n<=189)
        axis([-380 420 -300 600 0 50]);
        view(70-n,40);
    end


    if(n>=190)
        axis([-380 420 -300-((n-190)*17) 600-((n-190)*17) 0 50]);
        view(-120,40);
    end


    xlabel('x')
    x=[300 300];
    y=[-3000 600];
    x2=[-500 0];
    y2=[300 300];

    rectangle('Position',[-5000,-5000,300000,300000],'FaceColor',[0.5 0.5 0.5])

    rectangle('Position',[-700 -8000 800 8200],'FaceColor',[0.9 0.9 0.9],'Curvature',[0.5])
    rectangle('Position',[-700 400 800 300],'FaceColor',[0.9 0.9 0.9],'Curvature',[0.5 ])
    line(x,y,'Color','y','LineStyle','-','LineWidth',2)
    line(x+100,y,'Color','w','LineStyle','--','LineWidth',2)
    line(x-100,y,'Color','w','LineStyle','--','LineWidth',2)
    line(x2,y2,'Color','w','LineStyle','-','LineWidth',2)
    xlabel('x');ylabel('y');zlabel('z');
    


    subplot(2,2,3);

     hold on;

    patch(meshes(1),'FaceColor','b','EdgeColor','b');
    patch(meshes(2),'FaceColor','r','EdgeColor','r');
    patch(meshes(3),'FaceColor','r','EdgeColor','r');
    patch(meshes(4),'FaceColor','b','EdgeColor','b');
    patch(meshes(5),'FaceColor','r','EdgeColor','r');
    patch(meshes(6),'FaceColor','r','EdgeColor','r');
    patch(meshes(7),'FaceColor','b','EdgeColor','b');
    patch(meshes(8),'FaceColor','r','EdgeColor','r');
    patch(meshes(9),'FaceColor','r','EdgeColor','r');

    patch(meshes(10),'FaceColor','y','EdgeColor','y');

    if(n<80)
    axis([-500+(n*6) 100+(n*6) -300 600 0 100]);
    view(-90,5);
    end

    if(n>=80)&&(n<160)
        axis([-20 580 -300 600 0 100]);
        view(-90,5);
    end

    if(n>=160) && (n<=189)
        axis([-20 580 -300-((n-159)*30) 600-((n-159)*30) 0 100]);
        view((70-n)-((n-159)*2),5);
    end


    if(n>=190)
        axis([-20 580 -900-((n-190)*17) 0-((n-190)*17) 0 100]);
        view(-180,5);
    end


    xlabel('x')
    x=[300 300];
    y=[-3000 600];
    x2=[-500 0];
    y2=[300 300];

    rectangle('Position',[-5000,-5000,300000,300000],'FaceColor',[0.5 0.5 0.5])

    rectangle('Position',[-700 -8000 800 8200],'FaceColor',[0 1 0],'Curvature',[0.5])
    rectangle('Position',[-700 400 800 300],'FaceColor',[0 1 0],'Curvature',[0.5 ])
    line(x,y,'Color','y','LineStyle','-','LineWidth',2)
    line(x+100,y,'Color','w','LineStyle','--','LineWidth',2)
    line(x-100,y,'Color','w','LineStyle','--','LineWidth',2)
    line(x2,y2,'Color','w','LineStyle','-','LineWidth',2)
    xlabel('x');ylabel('y');zlabel('z');
    


    frame=getframe(gcf);
    writeVideo(video_file,frame);






    pause(0.000001);
end

close(video_file);