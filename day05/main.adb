with Ada.Text_IO;
with Ada.Integer_Text_IO;
with Ada.Strings.Fixed;
with Ada.Containers.Ordered_Sets;
with Ada.Containers.Vectors;
with Ada.Characters.Handling;

procedure Main is
   Input : Ada.Text_IO.File_Type;

   type Operation_Kind is
      (Concatenate,
      Multiply,
      Divide,
      Replace,
      Oct,
      Bksp);

   type Operation (Kind : Operation_Kind := Oct) is record
      case Kind is
         when Concatenate | Multiply | Divide =>
            Value : Integer := 0;
         When Replace =>
            From, To : Character := ' ';
         When Oct | Bksp =>
            null;
      end case;
   end record;

   procedure Execute
      (Self : Operation;
      Screen : in out Integer) is
   begin
      case Self.Kind is
         when Concatenate =>
            Screen := Screen * 10 + Self.Value;
         when Multiply =>
            Screen := Screen * Self.Value;
         when Divide =>
            Screen := Screen / Self.Value;
         when Replace =>
            declare
               Intermediate : String := Integer'Image (Screen);
            begin
               For I in Intermediate'range loop
                  if Intermediate (I) = Self.From then
                     Intermediate (I) := Self.To;
                  end if;
               end loop;

               Screen := Integer'Value (Intermediate);
            end;
         when Oct =>
            declare
               Raw : String (1 .. 32);
               Start : Natural;
            begin
               Ada.Integer_Text_IO.Put (To => Raw, Item => Screen, Base => 8); -- inserts into Raw string like 8#oct repr#
               Start := Ada.Strings.Fixed.Index (Raw, "8#") + 2; -- assuming non negative

               Screen := Integer'Value ( Raw (Start .. Raw'Last - 1));
            end;
         when Bksp =>
            Screen := Screen / 10;
      end case;
   end Execute;

   package Integer_Sets is new
      Ada.Containers.Ordered_Sets
         (Element_Type => Integer);

   package Operations_Vector is new
      Ada.Containers.Vectors
         (Index_Type => Natural,
         Element_Type => Operation);

   function Is_All_Digits (S : String) return Boolean is
      (S'Length > 0 and then (for all C of S => (Ada.Characters.Handling.Is_Digit (C))));

   function Parse (Line : String) return Operations_Vector.Vector is
      Pos : Positive := Line'First;
      Start : Natural;
      Finish : Natural;
      Operations : Operations_Vector.Vector;
   begin
      while Pos <= Line'Last loop
         Start := Ada.Strings.Fixed.Index (Line, "[", From => Pos);
         exit when Start = 0;

         Finish := Ada.Strings.Fixed.Index (Line, "]", From => Start + 1);
         exit when Finish = 0;

         declare
            Button : constant String := Line (Start+1..Finish-1);
         begin
            if Is_All_Digits (Button) then
               Operations.Append (Operation'(
                  Kind  => Concatenate,
                  Value => Integer'Value (Button)));
            elsif Button (Button'First) = '*' then
               Operations.Append (Operation'(
                  Kind  => Multiply,
                  Value => Integer'Value (Button (Button'First + 1 .. Button'Last))));
            elsif Button (Button'First) = '/' then
               Operations.Append (Operation'(
                  Kind  => Divide,
                  Value => Integer'Value (Button (Button'First + 1 .. Button'Last))));
            elsif Button = "oct" then
               Operations.Append (Operation'(Kind => Oct));
            elsif Button = "bksp" then
               Operations.Append (Operation'(Kind => Bksp));
            else
               Operations.Append (Operation'(
                  Kind => Replace,
                  From => Button (Button'First),
                  To   => Button (Button'Last)));
            end if;
         end;

         Pos := Finish + 1;
      end loop;

      return Operations;
   end Parse;

   function Bfs 
      (Operations : Operations_Vector.Vector;
      Max_Number: Integer)
      return Integer
   is
      Queue : Integer_Sets.Set;
      Visited : Integer_Sets.Set;
      Sum : Integer := 0;
      Screen : Integer;
   begin
      for Op of Operations loop
         Screen := 0;
         Execute (Op, Screen);
         Queue.Include (Screen);
         Visited.Include (Screen);
      end loop;

      while not Queue.Is_Empty loop
         Screen := Queue.First_Element;
         Queue.Delete_First;
         for Op of Operations loop
            declare
               Temp : Integer := Screen;
            begin
               Execute (Op, Temp);
               if Temp <= Max_Number and then not Visited.Contains (Temp) then
                  Queue.Include (Temp);
                  Visited.Include (Temp);
               end if;
            end;

         end loop;
      end loop;

      for Number of Visited loop
         Sum := Sum + Number;
      end loop;

      return Sum;
   end Bfs;

   function Part_One (Line : String) return Integer is
      Operations : Operations_Vector.Vector;
      Possible_Numbers : Integer_Sets.Set;

      Screen1, Screen2, Screen3 : Integer;
      Sum : Integer := 0;
   begin
      Operations := Parse (Line);

      for Op1 of Operations loop
         Screen1 := 0;
         Execute (Op1, Screen1);
         Possible_Numbers.Include (Screen1);

         for Op2 of Operations loop
            Screen2 := Screen1;
            Execute (Op2, Screen2);
            Possible_Numbers.Include (Screen2);

            for Op3 of Operations loop
               Screen3 := Screen2;
               Execute (Op3, Screen3);
               Possible_Numbers.Include (Screen3);
            end loop;
         end loop;
      end loop;

      for Number of Possible_Numbers loop
         Sum := Sum + Number;
      end loop;

      return Sum;
   end Part_One;

   function Part_Two (Line : String) return Integer is
      Operations : Operations_Vector.Vector;
   begin
      Operations := Parse (Line);

      return Bfs (Operations, 9999);
   end Part_Two;

begin
   Ada.Text_IO.Open (Input, Ada.Text_IO.In_File, "input");

   Ada.Text_IO.Put_Line("Part One:" & Part_One (Ada.Text_IO.Get_Line (Input))'Image);
   Ada.Text_IO.Reset (Input);
   Ada.Text_IO.Put_Line("Part Two:" & Part_Two (Ada.Text_IO.Get_Line (Input))'Image);

   Ada.Text_IO.Close (Input);
end Main;

